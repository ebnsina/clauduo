import AppKit
import SwiftUI

/// A black tab that wraps the notch (or sits at the top centre on screens without one).
/// Hover or click opens the panel.
@MainActor
final class NotchPanel: NSPanel {
    private static let earWidth: CGFloat = 44
    private static let plainWidth: CGFloat = 150

    private let tabView: TabView

    var label: String {
        get { tabView.model.label }
        set { tabView.model.label = newValue }
    }

    var critical: Bool {
        get { tabView.model.critical }
        set { tabView.model.critical = newValue }
    }

    /// Short text for the right ear, such as the 5-hour usage; the account initial when nil.
    var detail: String? {
        get { tabView.model.detail }
        set { tabView.model.detail = newValue }
    }

    init(onActivate: @escaping () -> Void) {
        tabView = TabView(onActivate: onActivate)
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        contentView = tabView
    }

    /// Prefers the built-in display with a notch; otherwise the main screen.
    func place() {
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
        let frame = screen.frame
        var notchWidth: CGFloat = 0
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            notchWidth = frame.width - left.width - right.width
        }
        let height = screen.safeAreaInsets.top > 0 ? screen.safeAreaInsets.top : NSStatusBar.system.thickness
        let width = notchWidth > 0 ? notchWidth + Self.earWidth * 2 : Self.plainWidth
        tabView.model.notchWidth = notchWidth
        setFrame(NSRect(x: frame.midX - width / 2, y: frame.maxY - height, width: width, height: height), display: true)
    }

    @Observable final class TabModel {
        var label = ""
        var detail: String?
        var critical = false
        var notchWidth: CGFloat = 0
    }

    /// Takes every click and hover itself so the SwiftUI drawing inside never swallows them.
    final class TabView: NSView {
        let model = TabModel()
        private let onActivate: () -> Void
        private var hoverTask: Task<Void, Never>?

        init(onActivate: @escaping () -> Void) {
            self.onActivate = onActivate
            super.init(frame: .zero)
            let host = NSHostingView(rootView: NotchTab(model: model))
            host.autoresizingMask = [.width, .height]
            addSubview(host)
            addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
        }

        required init?(coder: NSCoder) { fatalError("not used") }

        override func hitTest(_ point: NSPoint) -> NSView? { frame.contains(point) ? self : nil }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) { onActivate() }

        override func mouseEntered(with event: NSEvent) {
            // A short wait so passing the cursor over the menu bar doesn't pop the panel open.
            hoverTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(200))
                if !Task.isCancelled { onActivate() }
            }
        }

        override func mouseExited(with event: NSEvent) { hoverTask?.cancel() }
    }
}

private struct NotchTab: View {
    let model: NotchPanel.TabModel

    var body: some View {
        HStack(spacing: 0) {
            if model.notchWidth > 0 {
                Image(systemName: "person.2.fill").font(.system(size: 11)).frame(maxWidth: .infinity)
                Color.clear.frame(width: model.notchWidth)
                Text(model.detail ?? initial)
                    .foregroundStyle(model.critical ? Color.red : Color.white)
                    .font(.system(size: model.detail == nil ? 12 : 10, weight: .semibold, design: .rounded))
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
            } else {
                Label([model.label.isEmpty ? "Clauduo" : model.label, model.detail].compactMap { $0 }.joined(separator: " · "),
                      systemImage: "person.2.fill")
                    .font(.system(size: 11, weight: .medium)).lineLimit(1).padding(.horizontal, 10)
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10).fill(.black))
    }

    private var initial: String { String(model.label.prefix(1)).uppercased() }
}
