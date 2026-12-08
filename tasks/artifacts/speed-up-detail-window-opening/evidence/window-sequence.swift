import AppKit
import SwiftUI

struct FixtureBookmark { var title: String }
struct FixtureText { var contentPreview: String }
struct FixtureImage { var imagePath: String }
enum FixtureItemType: String { case bookmark }
struct AnyCollectionItem {
    let id = UUID()
    let itemType = FixtureItemType.bookmark
    let asBookmark: FixtureBookmark?
    let asTextItem: FixtureText? = nil
    let asImageItem: FixtureImage? = nil
}
@MainActor final class DataStorage: ObservableObject {
    static let shared = DataStorage()
    var items: [AnyCollectionItem] = []
    func item(for id: UUID) -> AnyCollectionItem? { items.first { $0.id == id } }
}
@MainActor final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    let locale = Locale(identifier: "en")
}
@MainActor final class ImageGenerationService: ObservableObject { static let shared = ImageGenerationService() }
@MainActor @Observable final class ItemDetailState {
    var currentItemId: UUID?
    func elapsedSinceOpenRequestMs() -> String { "fixture" }
}
enum Localization { static func string(_ key: String) -> String { key } }
struct LocalizedWindowTitle: View { init(_ key: String) {} ; var body: some View { Color.clear } }
struct ItemDetailView: View { let item: AnyCollectionItem; var body: some View { Text(item.asBookmark!.title) } }
enum FixtureLogCategory { case performance }
enum Log { static func info(_ message: String, category: FixtureLogCategory) { print(message) } }

@main struct WindowSequence {
    @MainActor static func main() async throws {
        _ = NSApplication.shared
        let detail = ItemDetailWindow()
        let state = ItemDetailState()
        let a = AnyCollectionItem(asBookmark: FixtureBookmark(title: "Alpha"))
        let b = AnyCollectionItem(asBookmark: FixtureBookmark(title: "Beta"))
        DataStorage.shared.items = [a, b]
        detail.prepare()
        func select(_ item: AnyCollectionItem) {
            state.currentItemId = item.id
            detail.present(item, state: state, onDoubleClick: nil)
        }
        let window = NSApp.windows.first { $0.identifier?.rawValue == "item-detail" }!
        let label = window.contentView!.subviews.compactMap { $0 as? NSTextField }.first!
        select(a)
        try await Task.sleep(for: .milliseconds(180))
        let host = window.contentView!.subviews.first { $0 !== label }!
        guard label.isHidden && !host.isHidden else { exit(2) }
        select(b)
        guard !label.isHidden && label.stringValue == "Beta" && host.isHidden else { exit(3) }
        select(a)
        let restoredImmediately = label.isHidden && !host.isHidden
        try await Task.sleep(for: .milliseconds(180))
        let restoredAfterDeferredWork = label.isHidden && !host.isHidden && window.contentView!.subviews.contains(host)
        print("A→B→A: immediate=\(restoredImmediately) settled=\(restoredAfterDeferredWork)")
        guard restoredImmediately && restoredAfterDeferredWork else { exit(4) }
        select(b)
        try await Task.sleep(for: .milliseconds(180))
        guard label.isHidden && !host.isHidden && window.contentView!.subviews.contains(host) else { exit(5) }
        window.close()
        guard !window.isVisible && !window.contentView!.subviews.contains(host) else { exit(6) }
        select(a)
        try await Task.sleep(for: .milliseconds(180))
        guard window.isVisible && label.isHidden && window.contentView!.subviews.contains(where: { $0 !== label && !$0.isHidden }) else { exit(7) }
        print("正常切换、关闭与重开通过")
        window.close()
    }
}
