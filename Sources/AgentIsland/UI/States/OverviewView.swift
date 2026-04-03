import SwiftUI

@MainActor
struct OverviewView: View {
    let sessions: [Session]
    var usageMonitor: UsageMonitor?
    @State private var expandedSessionId: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Usage Header
            usageHeader
                .padding(.horizontal, 10)
                .padding(.top, 8)
                .padding(.bottom, 6)

            // Divider
            Rectangle()
                .fill(AIColors.divider)
                .frame(height: 1)

            // Scrollable session list
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                        let isExpanded = expandedSessionId == session.id
                            || (expandedSessionId == nil && index == 0) // first session expanded by default

                        SessionCard(session: session, isHero: isExpanded)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(AIAnimation.panelSpring) {
                                    if expandedSessionId == session.id {
                                        // Already expanded — collapse it
                                        expandedSessionId = sessions.first?.id
                                    } else {
                                        expandedSessionId = session.id
                                    }
                                }
                            }
                            .padding(.horizontal, 4)

                        // Divider between sessions
                        if index < sessions.count - 1 {
                            Rectangle()
                                .fill(AIColors.divider)
                                .frame(height: 1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 2)
                        }
                    }
                }
            }
            .frame(maxHeight: 500)

            // Footer
            Text("Show all \(sessions.count) sessions")
                .font(.system(size: 9))
                .foregroundStyle(AIColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 6)
        }
        .frame(width: PanelSize.overview.width)
    }

    // MARK: - Usage Header

    private var usageHeader: some View {
        HStack(spacing: 0) {
            // Warning icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 9))
                .foregroundStyle(AIColors.statusApproval)
                .padding(.trailing, 4)

            if let monitor = usageMonitor {
                Group {
                    Text("5h ").foregroundStyle(AIColors.textSecondary)
                    + Text("\(monitor.usage5h) ").foregroundStyle(AIColors.brand).bold()
                    + Text("2h47m ").foregroundStyle(AIColors.textSecondary)
                    + Text("| ").foregroundStyle(AIColors.textTertiary)
                    + Text("7d ").foregroundStyle(AIColors.textSecondary)
                    + Text("\(monitor.usage7d) ").foregroundStyle(AIColors.brand).bold()
                    + Text("4d").foregroundStyle(AIColors.textSecondary)
                }
                .font(.system(size: 10, weight: .medium))
            } else {
                Group {
                    Text("5h ").foregroundStyle(AIColors.textSecondary)
                    + Text("29% ").foregroundStyle(AIColors.brand).bold()
                    + Text("2h47m ").foregroundStyle(AIColors.textSecondary)
                    + Text("| ").foregroundStyle(AIColors.textTertiary)
                    + Text("7d ").foregroundStyle(AIColors.textSecondary)
                    + Text("42% ").foregroundStyle(AIColors.brand).bold()
                    + Text("4d").foregroundStyle(AIColors.textSecondary)
                }
                .font(.system(size: 10, weight: .medium))
            }

            Spacer()

            HStack(spacing: 8) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(AIColors.textSecondary)

                Image(systemName: "gearshape.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(AIColors.textSecondary)
                    .onTapGesture {
                        NSApp.activate(ignoringOtherApps: true)
                        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                    }
            }
        }
    }
}
