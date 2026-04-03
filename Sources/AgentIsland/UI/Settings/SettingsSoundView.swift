import SwiftUI

struct SettingsSoundView: View {
    private let settings = SettingsStore.shared

    var body: some View {
        Form {
            Section {
                Toggle("启用音效", isOn: Bindable(settings).soundEnabled)

                if settings.soundEnabled {
                    HStack {
                        Image(systemName: "speaker")
                            .foregroundStyle(.secondary)
                        Slider(value: Bindable(settings).soundVolume, in: 0...1)
                        Image(systemName: "speaker.wave.3")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if settings.soundEnabled {
                Section("会话事件") {
                    SoundToggleRow(
                        title: "会话开始",
                        subtitle: "上升音阶 C-E-G",
                        icon: "play.circle",
                        isOn: Bindable(settings).soundSessionStart,
                        event: .sessionStart
                    )
                    SoundToggleRow(
                        title: "任务完成",
                        subtitle: "高音提示",
                        icon: "checkmark.circle",
                        isOn: Bindable(settings).soundSessionComplete,
                        event: .taskComplete
                    )
                    SoundToggleRow(
                        title: "任务错误",
                        subtitle: "低沉警告",
                        icon: "exclamationmark.triangle",
                        isOn: Bindable(settings).soundSessionError,
                        event: .taskError
                    )
                }

                Section("交互事件") {
                    SoundToggleRow(
                        title: "需要审批",
                        subtitle: "两声短促提示",
                        icon: "hand.raised",
                        isOn: Bindable(settings).soundApproval,
                        event: .approval
                    )
                    SoundToggleRow(
                        title: "任务确认",
                        subtitle: "单声确认",
                        icon: "hand.thumbsup",
                        isOn: Bindable(settings).soundConfirmation,
                        event: .confirmation
                    )
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

// MARK: - Sound Toggle Row

private struct SoundToggleRow: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool
    let event: SoundEvent

    var body: some View {
        HStack {
            Toggle(isOn: $isOn) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(title)
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Button {
                SoundManager.shared.play(event)
            } label: {
                Image(systemName: "play.fill")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .help("试听")
        }
    }
}
