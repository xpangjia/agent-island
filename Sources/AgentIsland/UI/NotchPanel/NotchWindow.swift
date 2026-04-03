import AppKit
import SwiftUI

@MainActor
final class NotchWindow {
    private var panel: NSPanel?
    private let stateManager: StateManager
    private let usageMonitor: UsageMonitor

    init(stateManager: StateManager, usageMonitor: UsageMonitor) {
        self.stateManager = stateManager
        self.usageMonitor = usageMonitor
    }

    func show() {
        guard let screen = NSScreen.main else { return }

        let hasNotch = screen.safeAreaInsets.top > 0
        let panelSize = PanelSize.overview // Max size for the window
        let screenFrame = screen.frame

        // Position: centered at top of screen
        let x = screenFrame.midX - panelSize.width / 2
        let y: CGFloat
        if hasNotch {
            // Align with bottom of notch
            y = screenFrame.maxY - screen.safeAreaInsets.top
        } else {
            // Top of screen for non-notch displays
            y = screenFrame.maxY - 36
        }

        let contentView = NotchContentView(stateManager: stateManager, usageMonitor: usageMonitor, hasNotch: hasNotch)
        let hostingView = NSHostingView(rootView: contentView)

        let panel = NSPanel(
            contentRect: NSRect(x: x, y: y - 560, width: panelSize.width, height: 560),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = hostingView
        panel.orderFrontRegardless()

        self.panel = panel

        // Watch for screen changes
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.repositionPanel()
            }
        }
    }

    private func repositionPanel() {
        guard let panel, let screen = NSScreen.main else { return }
        let hasNotch = screen.safeAreaInsets.top > 0
        let screenFrame = screen.frame
        let x = screenFrame.midX - panel.frame.width / 2
        let y: CGFloat
        if hasNotch {
            y = screenFrame.maxY - screen.safeAreaInsets.top
        } else {
            y = screenFrame.maxY - 36
        }
        panel.setFrameOrigin(NSPoint(x: x, y: y - panel.frame.height))
    }
}
