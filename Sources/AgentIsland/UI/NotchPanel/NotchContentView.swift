import SwiftUI

@MainActor
struct NotchContentView: View {
    @Bindable var stateManager: StateManager
    var usageMonitor: UsageMonitor
    let hasNotch: Bool

    private var cornerRadius: CGFloat {
        stateManager.panelState.size.cornerRadius
    }

    var body: some View {
        VStack(spacing: 0) {
            panelContent
                .frame(
                    width: stateManager.panelState.size.width,
                    alignment: .top
                )
                .fixedSize(horizontal: false, vertical: true)
                .clipped()
                .background(AIColors.bg)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: hasNotch ? 0 : cornerRadius,
                        bottomLeadingRadius: cornerRadius,
                        bottomTrailingRadius: cornerRadius,
                        topTrailingRadius: hasNotch ? 0 : cornerRadius
                    )
                )
                .shadow(color: .black.opacity(0.6), radius: 4, y: 2)
                .shadow(color: .black.opacity(0.3), radius: 12, y: 8)
                .animation(AIAnimation.panelSpring, value: stateManager.panelState)
                // IMPORTANT: hover only on the visible panel content, not the empty space below
                .onHover { hovering in
                    if hovering {
                        stateManager.onHoverEnter()
                    } else {
                        stateManager.onHoverExit()
                    }
                }

            Spacer()
        }
        .frame(maxWidth: 460, maxHeight: 600, alignment: .top)
        // Make the spacer area pass through mouse events
        .allowsHitTesting(stateManager.panelState != .compact || stateManager.panelState == .compact)
    }

    // MARK: - Content Switching

    @ViewBuilder
    private var panelContent: some View {
        switch stateManager.panelState {
        case .compact:
            CompactView(sessions: stateManager.sessions)
                .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))

        case .overview:
            OverviewView(sessions: stateManager.sessions, usageMonitor: usageMonitor)
                .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))

        case .approval(let request):
            ApprovalView(
                request: request,
                onApprove: { _ = stateManager.approve(request: request) },
                onDeny: { _ = stateManager.deny(request: request) },
                onAlwaysAllow: { _ = stateManager.allowAll(request: request) }
            )
            .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))

        case .ask(let request):
            AskView(
                request: request,
                onAnswer: { index in
                    _ = stateManager.answerQuestion(request: request, optionIndex: index)
                }
            )
            .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))

        case .approved:
            ApprovedView()
                .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))

        case .taskComplete(_, let summary):
            TaskCompleteView(summary: summary)
                .transition(.opacity.combined(with: .scale(scale: 0.95)).combined(with: .blur))
        }
    }
}

// MARK: - Blur Transition

private extension AnyTransition {
    static var blur: AnyTransition {
        .modifier(
            active: BlurModifier(radius: 4),
            identity: BlurModifier(radius: 0)
        )
    }
}

private struct BlurModifier: ViewModifier {
    let radius: CGFloat

    func body(content: Content) -> some View {
        content.blur(radius: radius)
    }
}
