import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var processMonitor: ProcessMonitor?
    private var timer: Timer?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            let img = NSImage(systemSymbolName: "terminal", accessibilityDescription: "SysBar")
            img?.isTemplate = true
            button.image = img
            button.action = #selector(togglePopover)
            button.target = self
        }

        let monitor = ProcessMonitor()
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 360, height: 400)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: PopoverContentView(monitor: monitor)
        )

        self.popover = popover
        self.processMonitor = monitor

        monitor.refresh()
        startPolling()
    }

    @objc func togglePopover() {
        guard let popover = popover, let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            processMonitor?.refresh()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    @objc func openSettings() {
        popover?.performClose(nil)

        if settingsWindow == nil {
            let hosting = NSHostingController(rootView: SettingsView())
            let window = NSWindow(contentViewController: hosting)
            window.title = "SysBar Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.delegate = self
            settingsWindow = window
        }

        // Accessory apps can't become the key application, so the window
        // never receives keyboard focus. Switch to regular while settings is
        // open, then back to accessory when it closes.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.center()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        if (notification.object as? NSWindow) === settingsWindow {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    private func startPolling() {
        timer = Timer.scheduledTimer(
            withTimeInterval: AppSettings.shared.refreshInterval,
            repeats: true
        ) { [weak self] _ in
            self?.processMonitor?.refresh()
            self?.updateMenuBarTitle()
        }
    }

    private func updateMenuBarTitle() {
        guard let monitor = processMonitor else { return }
        if AppSettings.shared.showCountInMenuBar {
            let count = monitor.processes.count
            statusItem?.button?.title = count > 0 ? " \(count)" : ""
        } else {
            statusItem?.button?.title = ""
        }
    }
}
