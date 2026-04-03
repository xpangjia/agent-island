import SwiftUI

@MainActor
struct DiffView: View {
    let lines: [DiffLine]
    var maxHeight: CGFloat = 80

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lines) { line in
                    HStack(spacing: 4) {
                        if let num = line.lineNumber {
                            Text("\(num)")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(AIColors.diffLineNumber)
                                .frame(width: 24, alignment: .trailing)
                        }
                        Text(line.content)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(textColor(for: line.type))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(bgColor(for: line.type))
                }
            }
        }
        .frame(maxHeight: maxHeight)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private func textColor(for type: DiffLineType) -> Color {
        switch type {
        case .added: AIColors.diffAddText
        case .removed: AIColors.diffRemoveText
        case .context: AIColors.textSecondary
        }
    }

    private func bgColor(for type: DiffLineType) -> Color {
        switch type {
        case .added: AIColors.diffAddBg
        case .removed: AIColors.diffRemoveBg
        case .context: .clear
        }
    }
}
