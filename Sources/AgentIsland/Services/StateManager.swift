import SwiftUI
import AppKit

@Observable
@MainActor
final class StateManager {
    var panelState: PanelState = .compact
    var sessions: [Session] = []
    var isHovering = false
    var approvalQueue: [ApprovalRequest] = []

    private var autoCollapseTask: Task<Void, Never>?

    // MARK: - Terminal Bundle IDs for Smart Suppression

    private static let terminalBundleIDs: Set<String> = [
        "com.googlecode.iterm2",
        "com.apple.Terminal",
        "com.mitchellh.ghostty",
        "com.microsoft.VSCode",
        "com.todesktop.230313mzl4w4u92",  // Cursor
    ]

    /// Returns true if the frontmost app is a terminal / code editor
    private var isFrontAppTerminal: Bool {
        guard let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else {
            return false
        }
        return Self.terminalBundleIDs.contains(bundleID)
    }

    // MARK: - Panel State Transitions

    func onHoverEnter() {
        guard panelState == .compact else { return }
        autoCollapseTask?.cancel()
        withAnimation(AIAnimation.panelSpring) {
            panelState = .overview
        }
    }

    func onHoverExit() {
        guard panelState == .overview else { return }
        autoCollapseTask?.cancel()
        autoCollapseTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            withAnimation(AIAnimation.panelSpring) {
                panelState = .compact
            }
        }
    }

    func collapse() {
        autoCollapseTask?.cancel()
        withAnimation(AIAnimation.panelSpring) {
            panelState = .compact
        }
    }

    // MARK: - Event Handling

    func handleEvent(_ event: AgentEvent) {
        switch event.type {
        case .sessionStart:
            let session = Session(
                id: event.sessionId,
                projectName: event.data?.projectName ?? "unknown",
                taskDescription: event.data?.cwd?.split(separator: "/").last.map(String.init) ?? "session",
                terminalApp: event.data?.terminalApp
            )
            sessions.insert(session, at: 0)

        case .sessionEnd:
            sessions.removeAll { $0.id == event.sessionId }

        case .toolPreUse:
            if let session = sessions.first(where: { $0.id == event.sessionId }) {
                session.status = .working
                session.lastActivityTime = .now
            }

        case .toolPostUse:
            if let session = sessions.first(where: { $0.id == event.sessionId }) {
                session.status = .working
                session.lastActivityTime = .now
            }

        case .permissionRequest:
            guard let data = event.data else { return }
            let request = ApprovalRequest(
                sessionId: event.sessionId,
                toolName: data.toolName ?? "Unknown",
                filePath: data.filePath,
                diff: parseDiff(data.diff),
                context: data.toolInput
            )
            approvalQueue.append(request)
            if let session = sessions.first(where: { $0.id == event.sessionId }) {
                session.status = .waitingApproval
            }
            // Smart suppression: don't auto-expand if user is in a terminal
            if !isFrontAppTerminal {
                withAnimation(AIAnimation.panelSpring) {
                    panelState = .approval(request)
                }
            }

        case .questionAsk:
            guard let data = event.data else { return }
            let request = AskRequest(
                sessionId: event.sessionId,
                question: data.question ?? "",
                options: data.options ?? []
            )
            if let session = sessions.first(where: { $0.id == event.sessionId }) {
                session.status = .waitingAnswer
            }
            withAnimation(AIAnimation.panelSpring) {
                panelState = .ask(request)
            }

        case .taskComplete:
            let summary = event.data?.summary ?? "Done"
            if let session = sessions.first(where: { $0.id == event.sessionId }) {
                session.status = .done
                session.aiResponse = summary
            }
            withAnimation(AIAnimation.panelSpring) {
                panelState = .taskComplete(sessionId: event.sessionId, summary: summary)
            }
            autoCollapseAfterDelay(seconds: 5)
        }
    }

    // MARK: - Approval Actions

    func approve(request: ApprovalRequest) -> ApprovalResponse {
        resolveApproval(request)
        return ApprovalResponse(requestId: request.id, decision: .allow)
    }

    func deny(request: ApprovalRequest) -> ApprovalResponse {
        resolveApproval(request)
        return ApprovalResponse(requestId: request.id, decision: .deny)
    }

    func allowAll(request: ApprovalRequest) -> ApprovalResponse {
        resolveApproval(request)
        return ApprovalResponse(requestId: request.id, decision: .allowAll)
    }

    func answerQuestion(request: AskRequest, optionIndex: Int) -> AskResponse {
        if let session = sessions.first(where: { $0.id == request.sessionId }) {
            session.status = .working
        }
        showApprovedThenCollapse()
        return AskResponse(requestId: request.id, selectedOption: optionIndex)
    }

    // MARK: - Private

    private func resolveApproval(_ request: ApprovalRequest) {
        approvalQueue.removeAll { $0.id == request.id }
        if let session = sessions.first(where: { $0.id == request.sessionId }) {
            session.status = .working
        }
        showApprovedThenCollapse()
    }

    private func showApprovedThenCollapse() {
        withAnimation(AIAnimation.panelSpring) {
            panelState = .approved
        }
        autoCollapseAfterApproved()
    }

    private func autoCollapseAfterDelay(seconds: Double) {
        autoCollapseTask?.cancel()
        autoCollapseTask = Task {
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            withAnimation(AIAnimation.panelSpring) {
                panelState = .compact
            }
        }
    }

    private func autoCollapseAfterApproved() {
        autoCollapseTask?.cancel()
        autoCollapseTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            if !approvalQueue.isEmpty {
                let next = approvalQueue[0]
                withAnimation(AIAnimation.panelSpring) {
                    panelState = .approval(next)
                }
            } else {
                withAnimation(AIAnimation.panelSpring) {
                    panelState = .compact
                }
            }
        }
    }

    private func parseDiff(_ raw: String?) -> [DiffLine] {
        guard let raw else { return [] }
        return raw.split(separator: "\n", omittingEmptySubsequences: false).enumerated().map { idx, line in
            let str = String(line)
            if str.hasPrefix("+") {
                return DiffLine(lineNumber: idx + 1, type: .added, content: str)
            } else if str.hasPrefix("-") {
                return DiffLine(lineNumber: idx + 1, type: .removed, content: str)
            } else {
                return DiffLine(lineNumber: idx + 1, type: .context, content: str)
            }
        }
    }

    // MARK: - Demo Data

    func loadDemoData() {
        // Only 2 sessions — matching what's actually running (like Vibe Island)
        let s1 = Session(
            id: "demo-1", projectName: "used-car-platform",
            taskDescription: "1、模板下载失败。{\"detail\":\"Template file...",
            terminalApp: "iTerm2", status: .working,
            userMessage: "1、报告要更新下，MinIO 文件存储除了大小，数据条目也要有；构建缓存也需要注明有几个缓存在..."
        )
        s1.aiResponse = "报告内容已经完整读出来了（上面已贴出），只是 SSH 连接超时了，不影响结..."
        s1.currentCommand = CommandInfo(type: "Bash", content: "cd /Users/punkjia/Documents/claude\\ thought/projec...")
        s1.subagents = [
            SubagentInfo(name: "@storage-script", description: "Storage usage investigation script"),
            SubagentInfo(name: "@fix-issues", description: "Fix 6 frontend/backend issues"),
            SubagentInfo(name: "@fix-vin", description: "VIN duplicate check on edit"),
            SubagentInfo(name: "@fix-report", description: "Update storage report script"),
            SubagentInfo(name: "@fix-delete", description: "Vehicle delete + model delete check"),
            SubagentInfo(name: "@perm-audit", agentType: "Explore", description: "Permission consistency audit", currentCommand: "$ cd /Users/punkjia/Documents/claude\\ thought/p..."),
        ]

        let s2 = Session(
            id: "demo-2", projectName: "agent-island",
            taskDescription: "新议题。开发一个mac版的灵动岛app，实时展示...",
            terminalApp: "iTerm2", status: .working,
            userMessage: "[Image: source: /Users/punkjia/.claude/image-ca..."
        )
        s2.aiResponse = "已重新启动。修复内..."
        s2.tasks = [
            TaskInfo(title: "Phase 1: 项目初始化 + Xcode 结构搭建", isCompleted: true),
            TaskInfo(title: "Phase 1: 收缩态 UI + 展开动画", isCompleted: true),
            TaskInfo(title: "Phase 2: 权限审批弹窗 + Diff 预览", isCompleted: true),
            TaskInfo(title: "Phase 2: 提问弹窗 + 完成通知", isCompleted: true),
            TaskInfo(title: "Phase 3: Socket 通信 + Bridge CLI", isCompleted: true),
            TaskInfo(title: "Phase 3: 多会话管理 + Overview", isCompleted: true),
            TaskInfo(title: "Phase 4: 终端跳转 + Usage 监控", isCompleted: true),
            TaskInfo(title: "Phase 4: 智能抑制 + 自动折叠", isCompleted: true),
            TaskInfo(title: "Phase 5: 设置面板 + 音效 + 打包", isCompleted: true),
        ]
        s2.subagents = [
            SubagentInfo(name: "@ui-agent", agentType: "general-purpose", description: "实现所有 SwiftUI 视图"),
            SubagentInfo(name: "@backend-agent", agentType: "general-purpose", description: "实现 Socket 通信和 Bridge CLI"),
            SubagentInfo(name: "@phase4-agent", agentType: "general-purpose", description: "Phase 4 终端跳转+Usage+智能抑制"),
            SubagentInfo(name: "@phase5-agent", agentType: "general-purpose", description: "Phase 5 设置面板+音效+打包"),
        ]

        sessions = [s1, s2]
    }
}
