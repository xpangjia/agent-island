import SwiftUI
import AppKit

@main
struct AgentIslandApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Settings window (Cmd+, or menu)
        Settings {
            SettingsView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notchWindow: NotchWindow?
    private let stateManager = StateManager()
    private let usageMonitor = UsageMonitor()
    private var socketServer: SocketServer?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApp.setActivationPolicy(.accessory)

        // Create status bar menu
        setupStatusBarMenu()

        // Start usage monitor
        usageMonitor.start()

        // Create notch panel
        notchWindow = NotchWindow(stateManager: stateManager, usageMonitor: usageMonitor)
        notchWindow?.show()

        // Start socket server
        socketServer = SocketServer(stateManager: stateManager)
        Task {
            await socketServer?.start()
        }

        // Load demo data for development
        #if DEBUG
        stateManager.loadDemoData()
        #endif
    }

    func applicationWillTerminate(_ notification: Notification) {
        socketServer?.stop()
        usageMonitor.stop()
    }

    // MARK: - Status Bar Menu

    private func setupStatusBarMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "circle.grid.2x1", accessibilityDescription: "Agent Island")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Agent Island", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }
}
