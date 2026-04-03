import Foundation

// MARK: - Bridge CLI for Agent Island
// Reads Claude Code hook data from environment variables and stdin,
// sends events to the Agent Island app via Unix Domain Socket.

let socketPath = "/tmp/agent-island.sock"

// MARK: - Read environment variables

let sessionId = ProcessInfo.processInfo.environment["CLAUDE_SESSION_ID"] ?? "unknown"
let toolName = ProcessInfo.processInfo.environment["CLAUDE_TOOL_NAME"]
let toolInput = ProcessInfo.processInfo.environment["CLAUDE_TOOL_INPUT"]
let projectDir = ProcessInfo.processInfo.environment["CLAUDE_PROJECT_DIR"]

// Determine hook type from arguments
let args = CommandLine.arguments
let hookType: String? = {
    if let idx = args.firstIndex(of: "--hook"), idx + 1 < args.count {
        return args[idx + 1]
    }
    return nil
}()

// Read stdin if available (Claude Code may pipe tool input here)
let stdinData: String? = {
    if isatty(STDIN_FILENO) == 0 {
        let data = FileHandle.standardInput.availableData
        if data.isEmpty { return nil }
        return String(data: data, encoding: .utf8)
    }
    return nil
}()

let effectiveToolInput = toolInput ?? stdinData

// MARK: - Build event

func buildEvent() -> [String: Any] {
    var event: [String: Any] = [
        "session_id": sessionId,
        "timestamp": Date().timeIntervalSince1970,
    ]

    var data: [String: Any] = [:]
    if let toolName { data["tool_name"] = toolName }
    if let effectiveToolInput { data["tool_input"] = effectiveToolInput }
    if let projectDir {
        data["cwd"] = projectDir
        data["project_name"] = (projectDir as NSString).lastPathComponent
    }

    switch hookType?.lowercased() {
    case "pretooluse":
        event["type"] = "tool.pre_use"
        if isPermissionSensitive(toolName) {
            event["type"] = "permission.request"
        }
    case "posttooluse":
        event["type"] = "tool.post_use"
    case "notification":
        event["type"] = "task.complete"
        if let stdinData { data["summary"] = stdinData }
    default:
        event["type"] = "session.start"
    }

    if !data.isEmpty {
        event["data"] = data
    }
    return event
}

/// Tools that require explicit user approval.
func isPermissionSensitive(_ tool: String?) -> Bool {
    guard let tool else { return false }
    let sensitive = ["Bash", "Write", "Edit", "execute_command", "write_file", "edit_file"]
    return sensitive.contains(tool)
}

// MARK: - Socket communication

func connectToSocket() -> Int32 {
    let fd = socket(AF_UNIX, SOCK_STREAM, 0)
    guard fd >= 0 else { return -1 }

    var addr = sockaddr_un()
    addr.sun_family = sa_family_t(AF_UNIX)
    socketPath.withCString { src in
        withUnsafeMutablePointer(to: &addr.sun_path) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: 104) { dest in
                _ = strncpy(dest, src, 104)
            }
        }
    }

    let result = withUnsafePointer(to: &addr) { ptr in
        ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockPtr in
            connect(fd, sockPtr, socklen_t(MemoryLayout<sockaddr_un>.size))
        }
    }

    guard result == 0 else {
        close(fd)
        return -1
    }
    return fd
}

func sendEvent(_ event: [String: Any], fd: Int32) -> Bool {
    guard let jsonData = try? JSONSerialization.data(withJSONObject: event),
          var payload = String(data: jsonData, encoding: .utf8) else {
        return false
    }
    payload += "\n" // newline delimiter

    let sent = payload.withCString { ptr in
        write(fd, ptr, strlen(ptr))
    }
    return sent > 0
}

func readResponse(fd: Int32, timeout: TimeInterval = 60) -> Data? {
    // Set socket read timeout
    var tv = timeval()
    tv.tv_sec = Int(timeout)
    tv.tv_usec = 0
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, socklen_t(MemoryLayout<timeval>.size))

    var buffer = Data()
    let chunkSize = 4096
    let chunk = UnsafeMutablePointer<UInt8>.allocate(capacity: chunkSize)
    defer { chunk.deallocate() }

    while true {
        let bytesRead = read(fd, chunk, chunkSize)
        if bytesRead <= 0 { break }
        buffer.append(chunk, count: bytesRead)

        // Check for newline delimiter
        if buffer.contains(0x0A) { break }
    }

    return buffer.isEmpty ? nil : buffer
}

// MARK: - Main

let event = buildEvent()

let fd = connectToSocket()
guard fd >= 0 else {
    // Socket not available — Agent Island app probably not running. Exit silently.
    exit(0)
}
defer { close(fd) }

guard sendEvent(event, fd: fd) else {
    exit(0)
}

// For permission requests, wait for approval response
let eventType = event["type"] as? String
if eventType == "permission.request" {
    if let responseData = readResponse(fd: fd, timeout: 60) {
        // Try to parse the response
        if let json = try? JSONSerialization.jsonObject(with: responseData) as? [String: Any],
           let decision = json["decision"] as? String {
            switch decision {
            case "allow", "allow_all":
                exit(0)  // Allow
            case "deny":
                exit(2)  // Deny
            default:
                exit(0)
            }
        }
    }
    // Timeout or parse failure — default allow to not block the user
    exit(0)
}

// Non-blocking events — exit immediately
exit(0)
