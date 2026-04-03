import SwiftUI

@MainActor
struct SessionCard: View {
    let session: Session
    var isHero: Bool = false

    var body: some View {
        if isHero {
            heroCard
        } else {
            compactRow
        }
    }

    // MARK: - Hero Card (Vibe Island expanded card — no background, no border)

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Row 1: project · task + tags
            HStack(spacing: 0) {
                Text(session.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AIColors.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 6)

                sessionTags
            }
            .padding(.bottom, 5)

            // Row 2: pixel icons + "你：xxx"
            if let msg = session.userMessage {
                HStack(alignment: .center, spacing: 4) {
                    PixelIcon(color: AIColors.brand, size: 10)
                    PixelIcon(color: AIColors.brand, size: 10)
                    Text("你：\(msg)")
                        .font(.system(size: 10))
                        .foregroundStyle(AIColors.textPrimary.opacity(0.55))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .padding(.bottom, 3)
            }

            // Row 3: current command — "Bash" blue + content grey
            if let cmd = session.currentCommand {
                HStack(alignment: .top, spacing: 5) {
                    Text(cmd.type)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(AIColors.statusWorking) // blue
                    Text(cmd.content)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(AIColors.textSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .padding(.bottom, 3)
            } else if let response = session.aiResponse {
                // Fallback: show AI response if no command
                Text(response)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(AIColors.textSecondary)
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .padding(.bottom, 3)
            }

            // Subagents block
            if !session.subagents.isEmpty {
                subagentsBlock
                    .padding(.top, 4)
            }

            // Tasks block
            if !session.tasks.isEmpty {
                tasksBlock
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        // No background, no border — directly on panel surface
    }

    // MARK: - Subagents Block (bordered card)

    private var subagentsBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Header
            Text("👥 Subagents (\(session.subagents.count))")
                .font(.system(size: 11))
                .foregroundStyle(AIColors.textSecondary)
                .padding(.bottom, 2)

            // Agent rows
            ForEach(session.subagents) { agent in
                VStack(alignment: .leading, spacing: 1) {
                    HStack(alignment: .top, spacing: 5) {
                        Circle()
                            .fill(agent.isActive ? AIColors.statusDone : AIColors.textTertiary)
                            .frame(width: 5, height: 5)
                            .padding(.top, 4)

                        Text(agent.name)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AIColors.textPrimary)

                        if let type = agent.agentType {
                            Text("(\(type))")
                                .font(.system(size: 9))
                                .foregroundStyle(AIColors.textTertiary)
                        }

                        Text(agent.description)
                            .font(.system(size: 10))
                            .foregroundStyle(AIColors.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }

                    // Sub-command line
                    if let cmd = agent.currentCommand {
                        HStack(spacing: 0) {
                            Text("  └ ")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(AIColors.textTertiary)
                            Text(cmd)
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(AIColors.textTertiary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Tasks Block (bordered card)

    private var tasksBlock: some View {
        let completed = session.tasks.filter(\.isCompleted).count
        let inProgress = session.tasks.filter { !$0.isCompleted }.count
        let displayTasks = session.tasks.prefix(3)
        let hiddenCompleted = max(0, completed - displayTasks.filter(\.isCompleted).count)

        return VStack(alignment: .leading, spacing: 3) {
            // Header
            Text("任务 (\(completed) 已完成, \(inProgress) 待处理)")
                .font(.system(size: 11))
                .foregroundStyle(AIColors.textSecondary)
                .padding(.bottom, 2)

            ForEach(Array(displayTasks)) { task in
                HStack(spacing: 5) {
                    Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                        .font(.system(size: 9))
                        .foregroundStyle(task.isCompleted ? AIColors.statusDone : AIColors.textTertiary)

                    Text(task.title)
                        .font(.system(size: 10))
                        .foregroundStyle(task.isCompleted ? AIColors.textTertiary : AIColors.textPrimary)
                        .strikethrough(task.isCompleted, color: AIColors.textTertiary)
                        .lineLimit(1)
                }
            }

            if hiddenCompleted > 0 {
                Text("... +\(hiddenCompleted) 已完成")
                    .font(.system(size: 9))
                    .foregroundStyle(AIColors.textTertiary)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Compact Row (single line, no details)

    private var compactRow: some View {
        HStack(spacing: 6) {
            StatusDot(status: session.status)

            Text(session.displayName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(AIColors.textPrimary.opacity(0.85))
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 4)

            sessionTags
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }

    // MARK: - Tags (agent type + terminal + time)

    private var sessionTags: some View {
        HStack(spacing: 3) {
            TagBadge(text: session.agentType.rawValue)
            if let term = session.terminalApp {
                TagBadge(text: term)
            }
            TagBadge(text: session.duration)
        }
    }
}
