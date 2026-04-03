import Foundation

@Observable
@MainActor
final class UsageMonitor {
    var usage5h: String = "N/A"
    var usage7d: String = "N/A"

    private var refreshTask: Task<Void, Never>?

    func start() {
        refresh()
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(30))
                guard !Task.isCancelled else { break }
                self?.refresh()
            }
        }
    }

    func stop() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    // MARK: - Private

    private func refresh() {
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let candidates = [
            homeDir.appendingPathComponent(".claude/usage.json"),
            homeDir.appendingPathComponent(".claude/.usage"),
        ]

        for path in candidates {
            guard let data = try? Data(contentsOf: path) else { continue }
            if parseUsage(data) { return }
        }

        usage5h = "N/A"
        usage7d = "N/A"
    }

    private func parseUsage(_ data: Data) -> Bool {
        // Try JSON parse — expect keys like "usage_5h_percent", "usage_7d_percent"
        // or nested structures; be lenient.
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return false
        }

        if let pct5h = extractPercent(json, keys: ["usage_5h_percent", "fiveHourPercent", "5h_percent", "percent_5h"]) {
            usage5h = "\(pct5h)%"
        } else if let raw5h = extractRawWindow(json, windowKey: "5h") {
            usage5h = raw5h
        } else {
            usage5h = "N/A"
        }

        if let pct7d = extractPercent(json, keys: ["usage_7d_percent", "sevenDayPercent", "7d_percent", "percent_7d"]) {
            usage7d = "\(pct7d)%"
        } else if let raw7d = extractRawWindow(json, windowKey: "7d") {
            usage7d = raw7d
        } else {
            usage7d = "N/A"
        }

        return true
    }

    private func extractPercent(_ json: [String: Any], keys: [String]) -> Int? {
        for key in keys {
            if let val = json[key] as? Double { return Int(val) }
            if let val = json[key] as? Int { return val }
        }
        return nil
    }

    private func extractRawWindow(_ json: [String: Any], windowKey: String) -> String? {
        // Look for nested structure with "used" / "limit" or "remaining"
        if let window = json[windowKey] as? [String: Any] {
            if let used = window["used"] as? Double, let limit = window["limit"] as? Double, limit > 0 {
                let pct = Int(used / limit * 100)
                return "\(pct)%"
            }
        }
        return nil
    }
}
