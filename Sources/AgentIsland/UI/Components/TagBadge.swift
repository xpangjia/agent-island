import SwiftUI

@MainActor
struct TagBadge: View {
    let text: String
    var color: Color = AIColors.textSecondary

    var body: some View {
        Text(text)
            .font(.system(size: 9))
            .foregroundStyle(color)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}
