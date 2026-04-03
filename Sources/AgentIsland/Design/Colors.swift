import SwiftUI

// MARK: - Agent Island Design Tokens (Yellow/Black — Simon Willison style)

enum AIColors {
    // Base — deep black
    static let bg = Color(hex: 0x0a0a0a)
    static let surface = Color(hex: 0x141414)
    static let surfaceHover = Color(hex: 0x1c1c1c)
    static let surfaceActive = Color(hex: 0x242424)
    static let elevated = Color(hex: 0x181818)

    // Text
    static let textPrimary = Color(hex: 0xf5f5f0)  // warm white
    static let textSecondary = Color(hex: 0x8a8a80)
    static let textTertiary = Color(hex: 0x505048)
    static let textInverse = Color(hex: 0x0a0a0a)

    // Brand — amber/yellow accent
    static let brand = Color(hex: 0xf0c040)         // primary yellow
    static let brandDim = Color(hex: 0xf0c040).opacity(0.12)
    static let brandGlow = Color(hex: 0xf0c040).opacity(0.18)

    // Border
    static let border = Color.white.opacity(0.07)
    static let borderHover = Color.white.opacity(0.14)
    static let divider = Color.white.opacity(0.05)

    // Status — yellow-tinted palette
    static let statusIdle = Color(hex: 0x505048)
    static let statusWorking = Color(hex: 0xf0c040)     // yellow — working
    static let statusApproval = Color(hex: 0xf59e0b)    // amber — needs attention
    static let statusAsk = Color(hex: 0x38bdf8)         // sky blue — question
    static let statusDone = Color(hex: 0x4ade80)        // green — done
    static let statusError = Color(hex: 0xf87171)       // red — error

    // Diff
    static let diffAddText = Color(hex: 0x86efac)
    static let diffAddBg = Color(red: 34/255, green: 197/255, blue: 94/255).opacity(0.08)
    static let diffRemoveText = Color(hex: 0xfca5a5)
    static let diffRemoveBg = Color(red: 239/255, green: 68/255, blue: 68/255).opacity(0.08)
    static let diffLineNumber = Color(hex: 0x505048)

    // Tag backgrounds
    static let tagBg = Color.white.opacity(0.07)
    static let tagBgHover = Color.white.opacity(0.12)
}

// MARK: - Agent Brand Colors

enum AgentType: String, CaseIterable, Sendable {
    case claude = "Claude"
    case codex = "Codex"
    case gemini = "Gemini"
    case cursor = "Cursor"
    case opencode = "OpenCode"
    case factory = "Factory"

    var color: Color {
        switch self {
        case .claude: Color(hex: 0xf0c040)    // yellow (brand color)
        case .codex: Color(hex: 0x4ade80)     // green
        case .gemini: Color(hex: 0x38bdf8)    // blue
        case .cursor: Color(hex: 0xc084fc)    // purple
        case .opencode: Color(hex: 0xfbbf24)  // amber
        case .factory: Color(hex: 0xf87171)   // red
        }
    }

    var dimColor: Color { color.opacity(0.10) }
    var glowColor: Color { color.opacity(0.15) }
}

// MARK: - Color Extension

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
