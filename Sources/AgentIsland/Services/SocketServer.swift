import Foundation

@MainActor
final class SocketServer: Sendable {
    private let stateManager: StateManager
    private let socketPath = "/tmp/agent-island.sock"

    private nonisolated(unsafe) var serverFD: Int32 = -1
    private nonisolated(unsafe) var isRunning = false
    private nonisolated(unsafe) var acceptTask: Task<Void, Never>?
    /// Maps request IDs to continuations waiting for a response (approval or ask).
    private nonisolated(unsafe) var pendingResponses: [String: ResponseContinuation] = [:]

    enum ResponseContinuation: Sendable {
        case approval(CheckedContinuation<ApprovalResponse, Never>)
        case ask(CheckedContinuation<AskResponse, Never>)
    }

    init(stateManager: StateManager) {
        self.stateManager = stateManager
    }

    // MARK: - Lifecycle

    func start() {
        // Remove stale socket file
        unlink(socketPath)

        // Create socket
        serverFD = socket(AF_UNIX, SOCK_STREAM, 0)
        guard serverFD >= 0 else {
            print("[SocketServer] Failed to create socket: \(errno)")
            return
        }

        // Bind
        var addr = sockaddr_un()
        addr.sun_family = sa_family_t(AF_UNIX)
        let pathBytes = socketPath.utf8CString
        withUnsafeMutableBytes(of: &addr.sun_path) { rawBuf in
            let dest = rawBuf.baseAddress!.assumingMemoryBound(to: CChar.self)
            for (i, byte) in pathBytes.enumerated() {
                dest[i] = byte
            }
        }

        let bindResult = withUnsafePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockPtr in
                bind(serverFD, sockPtr, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        guard bindResult == 0 else {
            print("[SocketServer] Bind failed: \(errno)")
            close(serverFD)
            serverFD = -1
            return
        }

        // Listen
        guard Darwin.listen(serverFD, 5) == 0 else {
            print("[SocketServer] Listen failed: \(errno)")
            close(serverFD)
            serverFD = -1
            return
        }

        isRunning = true
        print("[SocketServer] Listening on \(socketPath)")

        // Accept loop in background
        let fd = serverFD
        acceptTask = Task.detached { [weak self] in
            await self?.acceptLoop(serverFD: fd)
        }
    }

    func stop() {
        isRunning = false
        acceptTask?.cancel()
        acceptTask = nil

        if serverFD >= 0 {
            close(serverFD)
            serverFD = -1
        }
        unlink(socketPath)

        // Cancel all pending continuations
        for (_, cont) in pendingResponses {
            switch cont {
            case .approval(let c):
                c.resume(returning: ApprovalResponse(requestId: "cancelled", decision: .deny))
            case .ask(let c):
                c.resume(returning: AskResponse(requestId: "cancelled", selectedOption: 0))
            }
        }
        pendingResponses.removeAll()
    }

    // MARK: - Send response to waiting bridge

    func sendApprovalResponse(_ response: ApprovalResponse) {
        if let cont = pendingResponses.removeValue(forKey: response.requestId) {
            if case .approval(let c) = cont {
                c.resume(returning: response)
            }
        }
    }

    func sendAskResponse(_ response: AskResponse) {
        if let cont = pendingResponses.removeValue(forKey: response.requestId) {
            if case .ask(let c) = cont {
                c.resume(returning: response)
            }
        }
    }

    // MARK: - Accept Loop

    private nonisolated func acceptLoop(serverFD: Int32) async {
        while !Task.isCancelled {
            var clientAddr = sockaddr_un()
            var clientLen = socklen_t(MemoryLayout<sockaddr_un>.size)

            let clientFD = withUnsafeMutablePointer(to: &clientAddr) { ptr in
                ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockPtr in
                    accept(serverFD, sockPtr, &clientLen)
                }
            }

            guard clientFD >= 0 else {
                if Task.isCancelled { break }
                // EAGAIN or interrupted — brief yield then retry
                try? await Task.sleep(for: .milliseconds(50))
                continue
            }

            // Handle each connection concurrently
            Task.detached { [weak self] in
                await self?.handleConnection(clientFD: clientFD)
            }
        }
    }

    // MARK: - Connection Handler

    private nonisolated func handleConnection(clientFD: Int32) async {
        defer { close(clientFD) }

        // Read data (newline-delimited JSON)
        var buffer = Data()
        let chunkSize = 4096
        let chunk = UnsafeMutablePointer<UInt8>.allocate(capacity: chunkSize)
        defer { chunk.deallocate() }

        // Read until we get a complete line
        while !Task.isCancelled {
            let bytesRead = read(clientFD, chunk, chunkSize)
            if bytesRead <= 0 { break }
            buffer.append(chunk, count: bytesRead)

            // Process complete lines
            while let newlineRange = buffer.range(of: Data([0x0A])) {
                let lineData = buffer.subdata(in: buffer.startIndex..<newlineRange.lowerBound)
                buffer.removeSubrange(buffer.startIndex...newlineRange.lowerBound)

                guard !lineData.isEmpty else { continue }
                await processMessage(lineData, clientFD: clientFD)
            }

            // If no more data expected and buffer has content (no trailing newline)
            if bytesRead < chunkSize && !buffer.isEmpty {
                await processMessage(buffer, clientFD: clientFD)
                buffer.removeAll()
                break
            }
        }
    }

    private nonisolated func processMessage(_ data: Data, clientFD: Int32) async {
        let decoder = JSONDecoder()
        guard let event = try? decoder.decode(AgentEvent.self, from: data) else {
            print("[SocketServer] Failed to decode event from \(data.count) bytes")
            return
        }

        // Dispatch to MainActor for state updates
        let needsResponse = event.type == .permissionRequest || event.type == .questionAsk
        let requestId = UUID().uuidString

        // Create a modified event is not needed; we use requestId to track the pending response
        await MainActor.run {
            self.stateManager.handleEvent(event)
        }

        if needsResponse {
            // Wait for user response via continuation
            let responseData: Data?

            if event.type == .permissionRequest {
                let response: ApprovalResponse = await withCheckedContinuation { continuation in
                    // Find the request that was just added
                    Task { @MainActor in
                        if let request = self.stateManager.approvalQueue.last {
                            self.pendingResponses[request.id] = .approval(continuation)
                        } else {
                            // No request found, auto-deny
                            continuation.resume(returning: ApprovalResponse(requestId: requestId, decision: .deny))
                        }
                    }
                }
                responseData = try? JSONEncoder().encode(response)
            } else {
                let response: AskResponse = await withCheckedContinuation { continuation in
                    Task { @MainActor in
                        // Use session ID + type to identify the pending ask
                        self.pendingResponses["\(event.sessionId)-ask"] = .ask(continuation)
                    }
                }
                responseData = try? JSONEncoder().encode(response)
            }

            // Write response back to client
            if let responseData {
                var toSend = responseData
                toSend.append(0x0A) // newline delimiter
                toSend.withUnsafeBytes { ptr in
                    _ = Foundation.write(clientFD, ptr.baseAddress!, toSend.count)
                }
            }
        }
    }
}
