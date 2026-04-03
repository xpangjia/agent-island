import SwiftUI

@MainActor
struct CompactView: View {
    let sessions: [Session]

    private var mostActiveSession: Session? {
        sessions.first { $0.status == .waitingApproval }
            ?? sessions.first { $0.status == .waitingAnswer }
            ?? sessions.first { $0.status == .working }
            ?? sessions.first
    }

    private var mostActiveStatus: SessionStatus {
        mostActiveSession?.status ?? .idle
    }

    private var statusText: String {
        guard let session = mostActiveSession else { return "No sessions" }
        return session.displayName
    }

    var body: some View {
        HStack(spacing: 6) {
            // Left: dot + emoji + text
            HStack(spacing: 5) {
                PixelIcon(color: AIColors.brand, size: 12)
                PixelIcon(color: AIColors.brand, size: 12)
                Text(statusText)
                    .font(.system(size: 11))
                    .foregroundStyle(AIColors.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            Spacer(minLength: 4)

            // Right: session count badge
            if sessions.count > 0 {
                Text("\(sessions.count)")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(AIColors.textSecondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Color.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .padding(.horizontal, 10)
        .frame(width: PanelSize.compact.width, height: PanelSize.compact.height)
    }
}
