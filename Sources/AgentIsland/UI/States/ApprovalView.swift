import SwiftUI

@MainActor
struct ApprovalView: View {
    let request: ApprovalRequest
    let onApprove: () -> Void
    let onDeny: () -> Void
    let onAlwaysAllow: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 5) {
                StatusDot(status: .waitingApproval)
                Text("Permission Request")
                    .font(.system(size: 11))
                    .foregroundStyle(AIColors.textPrimary)
            }
            .padding(.top, 8)

            // Tool info
            HStack(spacing: 4) {
                Text("⚠")
                    .font(.system(size: 10))
                toolLabel
            }

            // Diff preview
            if !request.diff.isEmpty {
                DiffView(lines: request.diff, maxHeight: 80)
            }

            // Action buttons
            HStack(spacing: 6) {
                // Deny
                Button(action: onDeny) {
                    Text("Deny ⌘N")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AIColors.textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)

                Spacer()

                // Always Allow
                Button(action: onAlwaysAllow) {
                    Text("Always Allow")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AIColors.statusDone)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AIColors.statusDone.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)

                // Allow
                Button(action: onApprove) {
                    Text("Allow ⌘Y")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AIColors.textInverse)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 10)
        .frame(width: PanelSize.approval.width)
    }

    private var toolLabel: some View {
        Group {
            if let path = request.filePath {
                Text("\(request.toolName) ")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(AIColors.statusApproval)
                + Text(path)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(AIColors.textSecondary)
            } else {
                Text(request.toolName)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(AIColors.statusApproval)
            }
        }
        .lineLimit(1)
    }
}
