#if os(macOS)
import AppKit
import SwiftUI

/// Measures natural page content independently of the scroll viewport.
enum SettingsContentPage: Hashable {
    case basic, category, tag, organizationHeader, ai, advanced, about
}

struct SettingsContentHeightsKey: PreferenceKey {
    static let defaultValue: [SettingsContentPage: CGFloat] = [:]

    static func reduce(value: inout [SettingsContentPage: CGFloat], nextValue: () -> [SettingsContentPage: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct SettingsOrganizationPageKey: PreferenceKey {
    static let defaultValue: SettingsContentPage? = nil

    static func reduce(value: inout SettingsContentPage?, nextValue: () -> SettingsContentPage?) {
        if let page = nextValue() {
            value = page
        }
    }
}

extension View {
    func settingsContentHeight(_ page: SettingsContentPage) -> some View {
        background {
            GeometryReader { geometry in
                Color.clear.preference(key: SettingsContentHeightsKey.self, value: [page: geometry.size.height])
            }
        }
    }
}

/// SwiftUI owns tab selection and measurement; AppKit animates the backing window.
struct SettingsWindowSizing: NSViewRepresentable {
    let contentHeight: CGFloat
    var usesMaximumHeight = false

    func makeNSView(context: Context) -> SizingView {
        SizingView()
    }

    func updateNSView(_ nsView: SizingView, context: Context) {
        guard abs(nsView.contentHeight - contentHeight) > 1 || nsView.usesMaximumHeight != usesMaximumHeight else { return }
        nsView.contentHeight = contentHeight
        nsView.usesMaximumHeight = usesMaximumHeight
        nsView.scheduleResize()
    }

    final class SizingView: NSView {
        var contentHeight: CGFloat = 0
        var usesMaximumHeight = false
        private var resizeScheduled = false

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            scheduleResize()
        }

        func scheduleResize() {
            guard !resizeScheduled else { return }
            resizeScheduled = true
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.resizeScheduled = false
                self.resizeWindow()
            }
        }

        private func resizeWindow() {
            guard let window, let screen = window.screen, contentHeight > 0 else { return }
            let visibleFrame = screen.visibleFrame.insetBy(dx: 0, dy: 8)
            let chromeHeight = window.frame.height - window.contentLayoutRect.height
            let desiredFrameHeight = usesMaximumHeight ? 800 : ceil(contentHeight + chromeHeight)
            let frameHeight = min(desiredFrameHeight, visibleFrame.height, 800)
            guard abs(window.frame.height - frameHeight) > 1 else { return }

            var frame = window.frame
            frame.origin.y = min(max(frame.maxY - frameHeight, visibleFrame.minY), visibleFrame.maxY - frameHeight)
            frame.size.height = frameHeight
            window.setFrame(frame, display: true, animate: window.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
        }
    }
}
#endif
