import AppKit

@MainActor
enum TerminalJumper {

    private static let bundleIDs: [String: String] = [
        "iterm2": "com.googlecode.iterm2",
        "iterm": "com.googlecode.iterm2",
        "ghostty": "com.mitchellh.ghostty",
        "ghostty-tmux": "com.mitchellh.ghostty",
        "terminal": "com.apple.Terminal",
        "terminal.app": "com.apple.Terminal",
        "vscode": "com.microsoft.VSCode",
        "cursor": "com.todesktop.230313mzl4w4u92",
        "warp": "dev.warp.Warp-Stable",
        "alacritty": "org.alacritty",
        "kitty": "net.kovidgoyal.kitty",
    ]

    static func jumpToSession(_ session: Session) {
        guard let terminalApp = session.terminalApp else { return }
        let key = terminalApp.lowercased()

        if let bundleID = bundleIDs[key] {
            activateByBundleID(bundleID)
        } else {
            activateByName(terminalApp)
        }
    }

    private static func activateByBundleID(_ bundleID: String) {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.bundleIdentifier == bundleID }) {
            app.activate()
        }
    }

    private static func activateByName(_ name: String) {
        if let app = NSWorkspace.shared.runningApplications.first(where: {
            $0.localizedName?.localizedCaseInsensitiveContains(name) == true
        }) {
            app.activate()
        }
    }
}
