import SwiftUI

/// A tiny pixel-art character icon drawn with SwiftUI Canvas.
/// 8x8 grid of small squares forming a simple character silhouette.
@MainActor
struct PixelIcon: View {
    var color: Color = AIColors.brand
    var size: CGFloat = 12

    // 8x8 bitmap: 1 = filled, 0 = empty
    // Simple character: head + body + legs
    private static let bitmap: [[UInt8]] = [
        [0, 0, 1, 1, 1, 1, 0, 0],
        [0, 1, 1, 1, 1, 1, 1, 0],
        [0, 1, 0, 1, 1, 0, 1, 0],
        [0, 1, 1, 1, 1, 1, 1, 0],
        [0, 0, 1, 1, 1, 1, 0, 0],
        [0, 1, 1, 1, 1, 1, 1, 0],
        [0, 1, 0, 1, 1, 0, 1, 0],
        [0, 1, 0, 0, 0, 0, 1, 0],
    ]

    var body: some View {
        Canvas { context, canvasSize in
            let cellW = canvasSize.width / 8
            let cellH = canvasSize.height / 8

            for row in 0..<8 {
                for col in 0..<8 {
                    guard Self.bitmap[row][col] == 1 else { continue }
                    let rect = CGRect(
                        x: CGFloat(col) * cellW,
                        y: CGFloat(row) * cellH,
                        width: cellW,
                        height: cellH
                    )
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .frame(width: size, height: size)
    }
}
