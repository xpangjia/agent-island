import Foundation

enum PanelState: Equatable, Sendable {
    case compact
    case overview
    case approval(ApprovalRequest)
    case ask(AskRequest)
    case approved
    case taskComplete(sessionId: String, summary: String)

    var size: PanelSize {
        switch self {
        case .compact: .compact
        case .overview: .overview
        case .approval: .approval
        case .ask: .ask
        case .approved: .approved
        case .taskComplete: .approved
        }
    }

    var isExpanded: Bool {
        self != .compact && self != .approved
    }
}

struct ApprovalRequest: Equatable, Sendable, Identifiable {
    let id: String
    let sessionId: String
    let toolName: String
    let filePath: String?
    let diff: [DiffLine]
    let context: String?
    let timestamp: Date

    init(id: String = UUID().uuidString, sessionId: String, toolName: String, filePath: String? = nil, diff: [DiffLine] = [], context: String? = nil, timestamp: Date = .now) {
        self.id = id
        self.sessionId = sessionId
        self.toolName = toolName
        self.filePath = filePath
        self.diff = diff
        self.context = context
        self.timestamp = timestamp
    }
}

struct DiffLine: Equatable, Sendable, Identifiable {
    let id = UUID()
    let lineNumber: Int?
    let type: DiffLineType
    let content: String
}

enum DiffLineType: Equatable, Sendable {
    case added
    case removed
    case context
}

struct AskRequest: Equatable, Sendable, Identifiable {
    let id: String
    let sessionId: String
    let question: String
    let options: [String]
    let timestamp: Date

    init(id: String = UUID().uuidString, sessionId: String, question: String, options: [String] = [], timestamp: Date = .now) {
        self.id = id
        self.sessionId = sessionId
        self.question = question
        self.options = options
        self.timestamp = timestamp
    }
}
