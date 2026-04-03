import SwiftUI

@MainActor
struct TaskCompleteView: View {
    let summary: String

    var body: some View {
        HStack(spacing: 6) {
            Text("\u{2713}")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(AIColors.statusDone)

            Text("Task completed")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AIColors.statusDone)

            Text("—")
                .font(.system(size: 10))
                .foregroundStyle(AIColors.textTertiary)

            Text(summary)
                .font(.system(size: 10))
                .foregroundStyle(AIColors.textSecondary)
                .lineLimit(1)
        }
        .frame(width: PanelSize.approved.width, height: PanelSize.approved.height)
    }
}
