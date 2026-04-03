import SwiftUI

struct SettingsGeneralView: View {
    private let settings = SettingsStore.shared

    @State private var hookInstalled: Bool = HookInstaller.isInstalled()

    var body: some View {
        Form {
            Section("系统") {
                Toggle("登录时自动启动", isOn: Bindable(settings).launchAtLogin)
            }

            Section("行为") {
                Toggle("全屏时隐藏", isOn: Bindable(settings).hideInFullscreen)
                Toggle("无活跃会话时自动隐藏", isOn: Bindable(settings).autoHideNoSessions)
                Toggle("智能抑制（专注模式）", isOn: Bindable(settings).smartSuppression)
                Toggle("鼠标离开自动收起", isOn: Bindable(settings).autoCollapse)
                Toggle("显示用量统计", isOn: Bindable(settings).showUsage)
            }

            Section("CLI Hooks") {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Claude Code Hooks")
                            .font(.body)
                        Text(hookInstalled ? "已安装" : "未安装")
                            .font(.caption)
                            .foregroundStyle(hookInstalled ? .green : .secondary)
                    }

                    Spacer()

                    if hookInstalled {
                        Button("卸载") {
                            do {
                                try HookInstaller.uninstall()
                                hookInstalled = false
                            } catch {
                                print("Uninstall failed: \(error)")
                            }
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Button("安装") {
                            do {
                                try HookInstaller.install()
                                hookInstalled = true
                            } catch {
                                print("Install failed: \(error)")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
