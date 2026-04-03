import Foundation
import SwiftUI

enum LayoutMode: String, CaseIterable, Sendable {
    case compact = "compact"
    case detailed = "detailed"

    var displayName: String {
        switch self {
        case .compact: "简洁"
        case .detailed: "详细"
        }
    }
}

@Observable
@MainActor
final class SettingsStore {
    static let shared = SettingsStore()

    // MARK: - System
    var launchAtLogin: Bool {
        didSet { UserDefaults.standard.set(launchAtLogin, forKey: "launchAtLogin") }
    }

    // MARK: - Behavior
    var hideInFullscreen: Bool {
        didSet { UserDefaults.standard.set(hideInFullscreen, forKey: "hideInFullscreen") }
    }
    var autoHideNoSessions: Bool {
        didSet { UserDefaults.standard.set(autoHideNoSessions, forKey: "autoHideNoSessions") }
    }
    var smartSuppression: Bool {
        didSet { UserDefaults.standard.set(smartSuppression, forKey: "smartSuppression") }
    }
    var autoCollapse: Bool {
        didSet { UserDefaults.standard.set(autoCollapse, forKey: "autoCollapse") }
    }
    var showUsage: Bool {
        didSet { UserDefaults.standard.set(showUsage, forKey: "showUsage") }
    }

    // MARK: - Display
    var layoutMode: LayoutMode {
        didSet { UserDefaults.standard.set(layoutMode.rawValue, forKey: "layoutMode") }
    }

    // MARK: - Sound
    var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled") }
    }
    var soundVolume: Double {
        didSet { UserDefaults.standard.set(soundVolume, forKey: "soundVolume") }
    }
    var soundSessionStart: Bool {
        didSet { UserDefaults.standard.set(soundSessionStart, forKey: "soundSessionStart") }
    }
    var soundSessionComplete: Bool {
        didSet { UserDefaults.standard.set(soundSessionComplete, forKey: "soundSessionComplete") }
    }
    var soundSessionError: Bool {
        didSet { UserDefaults.standard.set(soundSessionError, forKey: "soundSessionError") }
    }
    var soundApproval: Bool {
        didSet { UserDefaults.standard.set(soundApproval, forKey: "soundApproval") }
    }
    var soundConfirmation: Bool {
        didSet { UserDefaults.standard.set(soundConfirmation, forKey: "soundConfirmation") }
    }

    // MARK: - Init

    private init() {
        let defaults = UserDefaults.standard

        // Register defaults
        defaults.register(defaults: [
            "launchAtLogin": false,
            "hideInFullscreen": true,
            "autoHideNoSessions": true,
            "smartSuppression": true,
            "autoCollapse": true,
            "showUsage": false,
            "layoutMode": LayoutMode.compact.rawValue,
            "soundEnabled": true,
            "soundVolume": 0.7,
            "soundSessionStart": true,
            "soundSessionComplete": true,
            "soundSessionError": true,
            "soundApproval": true,
            "soundConfirmation": true,
        ])

        self.launchAtLogin = defaults.bool(forKey: "launchAtLogin")
        self.hideInFullscreen = defaults.bool(forKey: "hideInFullscreen")
        self.autoHideNoSessions = defaults.bool(forKey: "autoHideNoSessions")
        self.smartSuppression = defaults.bool(forKey: "smartSuppression")
        self.autoCollapse = defaults.bool(forKey: "autoCollapse")
        self.showUsage = defaults.bool(forKey: "showUsage")
        self.layoutMode = LayoutMode(rawValue: defaults.string(forKey: "layoutMode") ?? "compact") ?? .compact
        self.soundEnabled = defaults.bool(forKey: "soundEnabled")
        self.soundVolume = defaults.double(forKey: "soundVolume")
        self.soundSessionStart = defaults.bool(forKey: "soundSessionStart")
        self.soundSessionComplete = defaults.bool(forKey: "soundSessionComplete")
        self.soundSessionError = defaults.bool(forKey: "soundSessionError")
        self.soundApproval = defaults.bool(forKey: "soundApproval")
        self.soundConfirmation = defaults.bool(forKey: "soundConfirmation")
    }
}
