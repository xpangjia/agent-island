import SwiftUI

enum AIAnimation {
    // Panel expand/collapse: cubic-bezier(0.175, 0.885, 0.32, 1.1) - spring overshoot
    static let panelSpring = Animation.spring(response: 0.5, dampingFraction: 0.75, blendDuration: 0)

    // Content layer transition
    static let contentFade = Animation.easeOut(duration: 0.25)
    static let contentBlur = Animation.easeOut(duration: 0.3)
    static let contentScale = Animation.easeOut(duration: 0.35)

    // Hover feedback
    static let hover = Animation.easeInOut(duration: 0.15)

    // Status color change
    static let statusChange = Animation.easeInOut(duration: 0.3)

    // Glow appear
    static let glowAppear = Animation.easeOut(duration: 0.4)
}

// MARK: - Panel Dimensions

struct PanelSize {
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat

    static let compact = PanelSize(width: 240, height: 36, cornerRadius: 10)
    static let overview = PanelSize(width: 440, height: 175, cornerRadius: 14)
    static let approval = PanelSize(width: 440, height: 220, cornerRadius: 14)
    static let ask = PanelSize(width: 380, height: 165, cornerRadius: 14)
    static let approved = PanelSize(width: 260, height: 40, cornerRadius: 10)
}
