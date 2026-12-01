import AppKit
import SwiftUI

@main
@MainActor
enum ClauduoMain {
    private static let delegate = AppDelegate()

    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)  // no Dock icon
        app.delegate = delegate
        app.run()
    }
}

/// Owns the panel and shows it from either the menu bar item or the notch tab.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel()
    private let popover = NSPopover()
    private var statusItem: NSStatusItem?
    private var notch: NotchPanel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let host = NSHostingController(rootView: PanelView(model: model))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        popover.behavior = .transient

        model.onDisplayModeChange = { [weak self] in self?.applyDisplayMode() }
        model.onActiveChange = { [weak self] in self?.updateLabels() }
        applyDisplayMode()
        model.refreshAll()

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in MainActor.assumeIsolated { self?.notch?.place() } }

        if CommandLine.arguments.contains("--show-panel") { DispatchQueue.main.async { self.togglePanel() } }
    }

    private func applyDisplayMode() {
        popover.performClose(nil)
        switch model.displayMode {
        case .menuBar:
            notch?.orderOut(nil)
            notch = nil
            if statusItem == nil {
                let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
                item.button?.image = NSImage(systemSymbolName: "person.2.circle", accessibilityDescription: "Clauduo")
                item.button?.imagePosition = .imageLeading
                item.button?.target = self
                item.button?.action = #selector(togglePanel)
                statusItem = item
            }
        case .notch:
            if let statusItem { NSStatusBar.system.removeStatusItem(statusItem) }
            statusItem = nil
            if notch == nil { notch = NotchPanel(onActivate: { [weak self] in self?.showPanel() }) }
            notch?.place()
            notch?.orderFrontRegardless()
        }
        updateLabels()
    }

    private func updateLabels() {
        let name = model.list.active?.name ?? ""
        statusItem?.button?.title = name.isEmpty ? "" : " \(name)"
        notch?.label = name
    }

    @objc private func togglePanel() {
        popover.isShown ? popover.performClose(nil) : showPanel()
    }

    private func showPanel() {
        guard !popover.isShown, let anchor = statusItem?.button ?? notch?.contentView else { return }
        model.refreshAll()
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: anchor.bounds, of: anchor, preferredEdge: .minY)
    }
}
