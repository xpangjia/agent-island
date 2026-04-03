import Foundation

struct AgentEvent: Codable, Sendable {
    let type: EventType
    let sessionId: String
    let timestamp: Double?
    let data: EventData?

    enum EventType: String, Codable, Sendable {
        case sessionStart = "session.start"
        case sessionEnd = "session.end"
        case toolPreUse = "tool.pre_use"
        case toolPostUse = "tool.post_use"
        case permissionRequest = "permission.request"
        case questionAsk = "question.ask"
        case taskComplete = "task.complete"
    }

    struct EventData: Codable, Sendable {
        let toolName: String?
        let toolInput: String?
        let filePath: String?
        let diff: String?
        let question: String?
        let options: [String]?
        let summary: String?
        let cwd: String?
        let projectName: String?
        let terminalApp: String?

        enum CodingKeys: String, CodingKey {
            case toolName = "tool_name"
            case toolInput = "tool_input"
            case filePath = "file_path"
            case diff, question, options, summary, cwd
            case projectName = "project_name"
            case terminalApp = "terminal_app"
        }
    }
}

struct ApprovalResponse: Codable, Sendable {
    let requestId: String
    let decision: Decision

    enum Decision: String, Codable, Sendable {
        case allow
        case deny
        case allowAll = "allow_all"
    }

    enum CodingKeys: String, CodingKey {
        case requestId = "request_id"
        case decision
    }
}

struct AskResponse: Codable, Sendable {
    let requestId: String
    let selectedOption: Int

    enum CodingKeys: String, CodingKey {
        case requestId = "request_id"
        case selectedOption = "selected_option"
    }
}
