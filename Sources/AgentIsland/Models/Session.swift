import Foundation

// MARK: - Supporting Types

struct SubagentInfo: Identifiable, Sendable {
    let id = UUID()
    let name: String        // "@storage-script"
    let agentType: String?  // "(general-purpose)" or "(Explore)"
    let description: String
    var currentCommand: String? // "$ cd /Users/..."
    var isActive: Bool = true

    init(name: String, agentType: String? = nil, description: String, currentCommand: String? = nil, isActive: Bool = true) {
        self.name = name
        self.agentType = agentType
        self.description = description
        self.currentCommand = currentCommand
        self.isActive = isActive
    }
}

struct TaskInfo: Identifiable, Sendable {
    let id = UUID()
    let title: String
    let isCompleted: Bool
}

struct CommandInfo: Sendable, Equatable {
    let type: String    // "Bash", "Edit", "Read" etc.
    let content: String // command or file path
}

// MARK: - Session

@Observable
final class Session: Identifiable, Sendable {
    let id: String
    let agentType: AgentType
    let projectName: String
    let taskDescription: String
    let terminalApp: String?
    nonisolated(unsafe) var status: SessionStatus
    nonisolated(unsafe) var userMessage: String?
    nonisolated(unsafe) var aiResponse: String?
    nonisolated(unsafe) var startTime: Date
    nonisolated(unsafe) var lastActivityTime: Date
    nonisolated(unsafe) var subagents: [SubagentInfo] = []
    nonisolated(unsafe) var tasks: [TaskInfo] = []
    nonisolated(unsafe) var currentCommand: CommandInfo?

    init(
        id: String = UUID().uuidString,
        agentType: AgentType = .claude,
        projectName: String,
        taskDescription: String,
        terminalApp: String? = nil,
        status: SessionStatus = .working,
        userMessage: String? = nil,
        startTime: Date = .now
    ) {
        self.id = id
        self.agentType = agentType
        self.projectName = projectName
        self.taskDescription = taskDescription
        self.terminalApp = terminalApp
        self.status = status
        self.userMessage = userMessage
        self.startTime = startTime
        self.lastActivityTime = startTime
    }

    var displayName: String {
        "\(projectName) · \(taskDescription)"
    }

    var duration: String {
        let interval = Date.now.timeIntervalSince(startTime)
        if interval < 60 { return "<1m" }
        if interval < 3600 { return "\(Int(interval / 60))m" }
        return "\(Int(interval / 3600))h"
    }

    /// Session is stale if idle for more than 15 minutes
    var isStale: Bool {
        let idleInterval = Date.now.timeIntervalSince(lastActivityTime)
        return idleInterval > 15 * 60 && (status == .idle || status == .done)
    }
}

enum SessionStatus: String, Sendable {
    case idle
    case working
    case waitingApproval
    case waitingAnswer
    case done
    case error
}
