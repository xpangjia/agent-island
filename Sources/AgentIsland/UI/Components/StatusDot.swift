import SwiftUI

@MainActor
struct StatusDot: View {
    let status: SessionStatus
    var size: CGFloat = 6

    @State private var isPulsing = false

    var color: Color {
        switch status {
        case .idle: AIColors.statusIdle
        case .working: AIColors.statusWorking
        case .waitingApproval: AIColors.statusApproval
        case .waitingAnswer: AIColors.statusAsk
        case .done: AIColors.statusDone
        case .error: AIColors.statusError
        }
    }

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .opacity(isPulsing ? 0.4 : 1.0)
            .animation(
                status == .waitingApproval
                    ? .easeInOut(duration: 0.8).repeatForever(autoreverses: true)
                    : .default,
                value: isPulsing
            )
            .onAppear {
                isPulsing = status == .waitingApproval
            }
            .onChange(of: status) { _, newValue in
                isPulsing = newValue == .waitingApproval
            }
    }
}
