import SwiftUI

@MainActor
struct AskView: View {
    let request: AskRequest
    let onAnswer: (Int) -> Void

    @State private var hoveredIndex: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            Text("Question from Claude")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(AIColors.statusAsk)
                .padding(.top, 8)

            // Question
            Text(request.question)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AIColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            // Options
            VStack(spacing: 4) {
                ForEach(Array(request.options.enumerated()), id: \.offset) { index, option in
                    Button {
                        onAnswer(index)
                    } label: {
                        HStack(spacing: 8) {
                            // Number badge
                            Text("\(index + 1)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(AIColors.textPrimary)
                                .frame(width: 18, height: 18)
                                .background(AIColors.statusAsk.opacity(0.6))
                                .clipShape(RoundedRectangle(cornerRadius: 4))

                            Text(option)
                                .font(.system(size: 10))
                                .foregroundStyle(AIColors.textPrimary)
                                .lineLimit(1)

                            Spacer()
                        }
                        .padding(.vertical, 5)
                        .padding(.horizontal, 10)
                        .background(
                            hoveredIndex == index
                                ? AIColors.statusAsk.opacity(0.25)
                                : AIColors.statusAsk.opacity(0.15)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    .onHover { isHovering in
                        withAnimation(AIAnimation.hover) {
                            hoveredIndex = isHovering ? index : nil
                        }
                    }
                }
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 10)
        .frame(width: PanelSize.ask.width)
    }
}
