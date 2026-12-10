import AppKit
import SwiftUI
@testable import Seahorse

@main
struct ActualDetailProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        StoragePathManager.shared.customPath = "/tmp/seahorse-actual-text-detail-probe-data"
        let storage = DataStorage.shared
        let text = "# Heading\n\n" + String(repeating: "A long paragraph must stay inside the editor and keep the sidebar visible. 中文混排与超长网址 https://example.com/path/ ", count: 25) + "\n\n```swift\nlet value = 42\n```"
        let item = TextItem(content: text, categoryId: storage.categories[0].id)
        storage.addItem(AnyCollectionItem(item))
        let state = ItemDetailState()
        state.showItem(item.id, source: "isolated-text-detail-probe")
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            guard let window = app.windows.first(where: { $0.identifier?.rawValue == "item-detail" }) else { return }
            var results: [[String: Any]] = []
            let tree = descendants(window.contentView!).map { view -> [String: Any] in
                ["type": String(describing: type(of: view)), "width": view.frame.width,
                 "intrinsicWidth": view.intrinsicContentSize.width, "fittingWidth": view.fittingSize.width,
                 "translatesAutoresizing": view.translatesAutoresizingMaskIntoConstraints,
                 "stringCount": (view as? NSTextField)?.stringValue.count ?? -1,
                 "fontSize": (view as? NSTextField)?.font?.pointSize ?? -1,
                 "prefix": String(((view as? NSTextField)?.stringValue ?? "").prefix(80)),
                 "constraints": view.constraints.map { $0.description }]
            }
            try! JSONSerialization.data(withJSONObject: tree,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[1]).deletingLastPathComponent().appendingPathComponent("view-constraints.json"))
            for width: CGFloat in [0, 900, 650, 1200] {
                if width > 0 {
                    let label = window.contentView!.subviews.compactMap { $0 as? NSTextField }.first!
                    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
                    window.setContentSize(NSSize(width: width, height: 650))
                }
                window.contentView?.layoutSubtreeIfNeeded()
                try? await Task.sleep(for: .milliseconds(150))
                let views = descendants(window.contentView!)
                let textView = views.compactMap { $0 as? NSTextView }.first!
                let layout = textView.layoutManager!
                layout.ensureLayout(for: textView.textContainer!)
                let host = views.first { String(describing: type(of: $0)).contains("NSHostingView") }
                results.append(["requestedWidth":width,"windowWidth":window.frame.width,"contentMinWidth":window.contentMinSize.width,
                    "hostWidth":host?.frame.width ?? -1,"hostFittingWidth":host?.fittingSize.width ?? -1,
                    "editorWidth":textView.enclosingScrollView?.frame.width ?? -1,
                    "containerWidth":textView.textContainer!.containerSize.width,
                    "usedWidth":layout.usedRect(for: textView.textContainer!).width,"textUnchanged":textView.string == text])
            }
            try! JSONSerialization.data(withJSONObject: results,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
        }
        withExtendedLifetime(state) { app.run() }
    }
    @MainActor static func descendants(_ view: NSView) -> [NSView] { [view]+view.subviews.flatMap { descendants($0) } }
}
