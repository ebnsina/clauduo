import AppKit
import ClauduoCore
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
    private var usageTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let host = NSHostingController(rootView: PanelView(model: model))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        popover.behavior = .transient

        model.onDisplayModeChange = { [weak self] in self?.applyDisplayMode() }
        model.onActiveChange = { [weak self] in self?.updateLabels() }
        applyDisplayMode()
        model.refreshAll()
        model.reloadUsage()
        // The status line tap rewrites its file after every Claude reply; picking it up twice a minute is enough.
        usageTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.model.reloadUsage() }
        }

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in MainActor.assumeIsolated { self?.notch?.place() } }

        if CommandLine.arguments.contains("--show-panel") { DispatchQueue.main.async { self.togglePanel() } }
        if let i = CommandLine.arguments.firstIndex(of: "--snapshot"), i + 1 < CommandLine.arguments.count {
            snapshot(to: CommandLine.arguments[i + 1], settings: CommandLine.arguments.contains("--settings"))
        }
    }

    /// Renders the panel to a PNG and quits, after statuses have had a moment to load. For checking the UI and README images.
    private func snapshot(to path: String, settings: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [self] in
            let view = NSHostingView(rootView: PanelView(model: model, showSettings: settings)
                .background(Color(nsColor: .windowBackgroundColor)))
            view.appearance = NSApp.effectiveAppearance
            view.frame.size = view.fittingSize
            let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.contentView = view
            view.layoutSubtreeIfNeeded()
            guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { exit(1) }
            view.cacheDisplay(in: view.bounds, to: rep)
            do { try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path)) } catch { exit(1) }
            print("menu bar: \(statusItem?.button?.title ?? "-")\ntooltip: \(statusItem?.button?.toolTip ?? "-")")
            exit(0)
        }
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

    /// The bar shows the active account's usage ("5h 23% · W 40%"), red when a limit is nearly used up.
    /// The account name only shows when no usage is known; the tooltip has everything.
    private func updateLabels() {
        let active = model.list.active
        let usage = active.flatMap { model.usage[$0.id] }
        let name = active?.name ?? "Clauduo"
        let label = UsageLabel.compact(usage) { $0.formatted(date: .omitted, time: .shortened) }

        if let button = statusItem?.button {
            let color: NSColor = UsageLabel.isCritical(usage) ? .systemRed : .labelColor
            button.attributedTitle = NSAttributedString(
                string: " " + (label ?? name),
                attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular),
                             .foregroundColor: color])
            button.toolTip = [name, usage.map(UsageView.details)].compactMap { $0 }.joined(separator: "\n")
        }
        notch?.label = name
        notch?.detail = UsageLabel.highest(usage)
        notch?.critical = UsageLabel.isCritical(usage)
    }

    @objc private func togglePanel() {
        popover.isShown ? popover.performClose(nil) : showPanel()
    }

    private func showPanel() {
        guard !popover.isShown, let anchor = statusItem?.button ?? notch?.contentView else { return }
        model.refreshAll()
        model.reloadUsage()
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: anchor.bounds, of: anchor, preferredEdge: .minY)
    }
}
