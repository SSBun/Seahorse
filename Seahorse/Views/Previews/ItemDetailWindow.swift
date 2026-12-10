#if os(macOS)
import AppKit
import SwiftUI

@MainActor
final class ItemDetailWindow: NSObject, NSWindowDelegate {
    private var window: DetailWindow?
    private var titleLabel: NSTextField?
    private var detailHost: NSHostingView<ItemDetailWindowContent>?
    private var presentationTask: Task<Void, Never>?

    func prepare() {
        guard window == nil else { return }

        let size = NSSize(width: 1600, height: 1000)
        let window = DetailWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.identifier = NSUserInterfaceItemIdentifier("item-detail")
        window.delegate = self
        window.title = Localization.string("Item Detail")
        window.animationBehavior = .none
        window.isReleasedWhenClosed = false
        // 左侧内容至少300 pt，右侧栏300 pt，另留1 pt分隔线。
        window.contentMinSize = NSSize(width: 601, height: 500)
        window.center()
        window.setFrameAutosaveName("ItemDetailWindow")

        let label = NSTextField(labelWithString: "")
        label.font = .preferredFont(forTextStyle: .title2)
        label.alignment = .center
        label.lineBreakMode = .byTruncatingTail
        // 隐藏后的占位标题仍参与约束；允许截断，避免长标题反向撑开窗口。
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.translatesAutoresizingMaskIntoConstraints = false
        if let contentView = window.contentView {
            contentView.addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
                label.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.85)
            ])
        }
        self.window = window
        titleLabel = label
        // Allocate and lay out the window surface during startup without showing it.
        window.alphaValue = 0
        window.orderBack(nil)
        window.displayIfNeeded()
        window.orderOut(nil)
        window.alphaValue = 1
    }

    func present(_ item: AnyCollectionItem, state: ItemDetailState, onDoubleClick: (() -> Void)?) {
        prepare()
        guard let window, let contentView = window.contentView, let titleLabel else { return }
        window.trackDoubleClick(after: NSApp.currentEvent, action: onDoubleClick)

        presentationTask?.cancel()
        if let detailHost, detailHost.rootView.itemId == item.id {
            titleLabel.isHidden = true
            detailHost.isHidden = false
        } else {
            detailHost?.isHidden = true
            titleLabel.stringValue = item.asBookmark?.title
                ?? item.asTextItem?.contentPreview
                ?? item.asImageItem.map { URL(fileURLWithPath: $0.imagePath).lastPathComponent }
                ?? ""
            titleLabel.isHidden = false
            contentView.layoutSubtreeIfNeeded()
        }
        let title = Localization.string("Item Detail")
        if window.title != title { window.title = title }
        window.orderFrontRegardless()
        Log.info("detail_open window_ordered item_type=\(item.itemType.rawValue) elapsed_ms=\(state.elapsedSinceOpenRequestMs())", category: .performance)

        presentationTask = Task { @MainActor [weak self, weak state] in
            // Commit the small title surface before changing focus or mounting the editors.
            try? await Task.sleep(for: .milliseconds(35))
            guard !Task.isCancelled, let self, let state,
                  state.currentItemId == item.id, window.isVisible else { return }
            if NSApp.isActive, !window.isKeyWindow {
                window.makeKeyAndOrderFront(nil)
            }
            guard self.detailHost?.rootView.itemId != item.id else { return }
            titleLabel.isHidden = true
            let content = ItemDetailWindowContent(itemId: item.id, state: state)
            if let detailHost = self.detailHost {
                detailHost.rootView = content
                detailHost.isHidden = false
            } else {
                let host = NSHostingView(rootView: content)
                host.frame = contentView.bounds
                host.autoresizingMask = [.width, .height]
                contentView.addSubview(host)
                self.detailHost = host
            }
            Log.info("detail_open detail_mounted elapsed_ms=\(state.elapsedSinceOpenRequestMs())", category: .performance)
        }
    }

    func windowWillClose(_ notification: Notification) {
        presentationTask?.cancel()
        detailHost?.removeFromSuperview()
        detailHost = nil
    }

    private final class DetailWindow: NSWindow {
        private struct FirstClick {
            let location: NSPoint
            let timestamp: TimeInterval
            let action: () -> Void
        }

        private var firstClick: FirstClick?
        private var completedDoubleClick: (() -> Void)?
        private var clickExpiry: Task<Void, Never>?

        func trackDoubleClick(after event: NSEvent?, action: (() -> Void)?) {
            clickExpiry?.cancel()
            firstClick = nil
            completedDoubleClick = nil
            guard let event, event.type == .leftMouseUp, event.clickCount == 1,
                  let sourceWindow = event.window, sourceWindow !== self, let action else { return }
            firstClick = FirstClick(location: sourceWindow.convertPoint(toScreen: event.locationInWindow),
                                    timestamp: event.timestamp, action: action)
            clickExpiry = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(NSEvent.doubleClickInterval))
                guard !Task.isCancelled else { return }
                self?.firstClick = nil
                self?.completedDoubleClick = nil
            }
        }

        override func sendEvent(_ event: NSEvent) {
            // The newly opened detail window can cover the card before the second click arrives.
            if event.type == .leftMouseDown, let click = firstClick {
                firstClick = nil
                let position = convertPoint(toScreen: event.locationInWindow)
                if event.clickCount == 2,
                   event.timestamp - click.timestamp <= NSEvent.doubleClickInterval,
                   abs(position.x - click.location.x) <= 4, abs(position.y - click.location.y) <= 4 {
                    completedDoubleClick = click.action
                    return
                }
            } else if event.type == .leftMouseDragged, completedDoubleClick != nil {
                completedDoubleClick = nil
                return
            } else if event.type == .leftMouseUp, let action = completedDoubleClick {
                completedDoubleClick = nil
                action()
                return
            }
            super.sendEvent(event)
        }
    }
}

private struct ItemDetailWindowContent: View {
    let itemId: UUID
    let state: ItemDetailState
    @ObservedObject private var dataStorage = DataStorage.shared
    @ObservedObject private var language = LanguageManager.shared

    var body: some View {
        Group {
            if let item = dataStorage.item(for: itemId) {
                ItemDetailView(item: item)
                    .id(itemId)
            } else {
                Text("Select an item to view details")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .environment(state)
        .environmentObject(dataStorage)
        .environmentObject(ImageGenerationService.shared)
        .environment(\.locale, language.locale)
        .background { LocalizedWindowTitle("Item Detail").frame(width: 0, height: 0) }
    }
}
#endif
