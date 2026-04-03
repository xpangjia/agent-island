import SwiftUI

struct SettingsDisplayView: View {
    private let settings = SettingsStore.shared

    var body: some View {
        Form {
            Section("刘海预览") {
                NotchPreview(layoutMode: settings.layoutMode)
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
            }

            Section("布局模式") {
                Picker("模式", selection: Bindable(settings).layoutMode) {
                    ForEach(LayoutMode.allCases, id: \.self) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Text(settings.layoutMode == .compact
                    ? "仅显示状态指示器和会话数量"
                    : "显示会话详情、项目名和任务描述")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

// MARK: - Notch Preview

private struct NotchPreview: View {
    let layoutMode: LayoutMode

    var body: some View {
        ZStack(alignment: .top) {
            // Screen background
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(white: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )

            // Notch shape
            VStack(spacing: 0) {
                NotchShape()
                    .fill(Color.black)
                    .frame(width: 140, height: 28)

                // Status indicator below notch
                HStack(spacing: 4) {
                    Circle()
                        .fill(AIColors.statusWorking)
                        .frame(width: 6, height: 6)

                    if layoutMode == .detailed {
                        Text("2 sessions")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .padding(.top, 4)
            }
        }
    }
}

private struct NotchShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let r: CGFloat = 8

        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: 0, y: h - r))
        path.addQuadCurve(to: CGPoint(x: r, y: h), control: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: w - r, y: h))
        path.addQuadCurve(to: CGPoint(x: w, y: h - r), control: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: w, y: 0))
        path.closeSubpath()
        return path
    }
}
