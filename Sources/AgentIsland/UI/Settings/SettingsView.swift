import SwiftUI

enum SettingsTab: String, CaseIterable {
    case general = "通用"
    case display = "显示"
    case sound = "声音"

    var icon: String {
        switch self {
        case .general: "gearshape"
        case .display: "display"
        case .sound: "speaker.wave.2"
        }
    }
}

struct SettingsView: View {
    @State private var selectedTab: SettingsTab = .general

    var body: some View {
        TabView(selection: $selectedTab) {
            SettingsGeneralView()
                .tabItem {
                    Label(SettingsTab.general.rawValue, systemImage: SettingsTab.general.icon)
                }
                .tag(SettingsTab.general)

            SettingsDisplayView()
                .tabItem {
                    Label(SettingsTab.display.rawValue, systemImage: SettingsTab.display.icon)
                }
                .tag(SettingsTab.display)

            SettingsSoundView()
                .tabItem {
                    Label(SettingsTab.sound.rawValue, systemImage: SettingsTab.sound.icon)
                }
                .tag(SettingsTab.sound)
        }
        .frame(width: 480, height: 420)
    }
}
