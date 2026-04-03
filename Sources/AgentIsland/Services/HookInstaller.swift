import Foundation

struct HookInstaller {
    private static let settingsPath = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent(".claude/settings.json")

    private static let hookMarker = "agent-island"

    /// The path to the bridge binary. In dev it's in the build directory; in release it would be
    /// bundled inside the app or installed to a known location.
    static var bridgePath: String {
        // Check if running inside an app bundle
        if let bundlePath = Bundle.main.executableURL?
            .deletingLastPathComponent()
            .appendingPathComponent("AgentIslandBridge").path,
           FileManager.default.fileExists(atPath: bundlePath) {
            return bundlePath
        }

        // Fallback: look next to the main executable (Swift PM build)
        if let execURL = Bundle.main.executableURL {
            let sibling = execURL.deletingLastPathComponent()
                .appendingPathComponent("AgentIslandBridge").path
            if FileManager.default.fileExists(atPath: sibling) {
                return sibling
            }
        }

        // Last resort: well-known install path
        return "/usr/local/bin/agent-island-bridge"
    }

    // MARK: - Install

    static func install() throws {
        var settings = try loadSettings()
        var hooks = settings["hooks"] as? [String: Any] ?? [:]

        let hookTypes: [(key: String, hookType: String)] = [
            ("PreToolUse", "PreToolUse"),
            ("PostToolUse", "PostToolUse"),
            ("Notification", "Notification"),
        ]

        for (key, _) in hookTypes {
            var hookArray = hooks[key] as? [[String: Any]] ?? []

            // Check if already installed
            let alreadyInstalled = hookArray.contains { entry in
                if let cmd = entry["command"] as? String {
                    return cmd.contains(hookMarker)
                }
                return false
            }

            if !alreadyInstalled {
                let hookEntry: [String: Any] = [
                    "type": key,
                    "command": "\(bridgePath) --hook \(key.lowercased())",
                ]
                hookArray.append(hookEntry)
            }

            hooks[key] = hookArray
        }

        settings["hooks"] = hooks
        try saveSettings(settings)
        print("[HookInstaller] Hooks installed successfully")
    }

    // MARK: - Uninstall

    static func uninstall() throws {
        var settings = try loadSettings()
        guard var hooks = settings["hooks"] as? [String: Any] else { return }

        for key in ["PreToolUse", "PostToolUse", "Notification"] {
            guard var hookArray = hooks[key] as? [[String: Any]] else { continue }
            hookArray.removeAll { entry in
                if let cmd = entry["command"] as? String {
                    return cmd.contains(hookMarker)
                }
                return false
            }
            hooks[key] = hookArray.isEmpty ? nil : hookArray
        }

        if (hooks as NSDictionary).count == 0 {
            settings.removeValue(forKey: "hooks")
        } else {
            settings["hooks"] = hooks
        }

        try saveSettings(settings)
        print("[HookInstaller] Hooks uninstalled successfully")
    }

    // MARK: - Status

    static func isInstalled() -> Bool {
        guard let settings = try? loadSettings(),
              let hooks = settings["hooks"] as? [String: Any] else {
            return false
        }

        // Check if at least PreToolUse hook exists
        guard let preToolUse = hooks["PreToolUse"] as? [[String: Any]] else { return false }
        return preToolUse.contains { entry in
            (entry["command"] as? String)?.contains(hookMarker) == true
        }
    }

    // MARK: - Private

    private static func loadSettings() throws -> [String: Any] {
        let url = settingsPath
        guard FileManager.default.fileExists(atPath: url.path) else {
            return [:]
        }
        let data = try Data(contentsOf: url)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return [:]
        }
        return json
    }

    private static func saveSettings(_ settings: [String: Any]) throws {
        let url = settingsPath

        // Ensure directory exists
        let dir = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let data = try JSONSerialization.data(
            withJSONObject: settings,
            options: [.prettyPrinted, .sortedKeys]
        )
        try data.write(to: url, options: .atomic)
    }
}
