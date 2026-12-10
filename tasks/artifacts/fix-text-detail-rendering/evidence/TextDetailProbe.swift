import AppKit
import SwiftUI
@testable import Seahorse

typealias DataStorage = Seahorse.DataStorage
typealias TextItem = Seahorse.TextItem
typealias AnyCollectionItem = Seahorse.AnyCollectionItem

@main
struct TextDetailProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        StoragePathManager.shared.customPath = "/tmp/seahorse-text-detail-probe-data"
        let database = MockDatabase()
        let category = Seahorse.Category(name: "None", icon: "folder", color: .blue)
        try! database.saveCategory(category)
        let paragraph = String(repeating: "A long paragraph must wrap within the editor without moving the Details sidebar off screen. 中文与 English 混排也应保持原文。 ", count: 20)
        let content = "# Markdown heading\n\n" + paragraph + "\n\n1. First item\n2. Second item\n\n```swift\nlet address = \"https://example.com/" + String(repeating: "longpath", count: 60) + "\"\n```\n\n" + String(repeating: "tail line\n", count: 40)
        let item = TextItem(content: content, categoryId: category.id)
        try! database.saveItem(AnyCollectionItem(item))
        let storage = DataStorage(database: database)
        let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 900, height: 650), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.title = "Text Detail Rendering Probe"
        let host = NSHostingView(rootView: ProbeRoot(item: item, storage: storage))
        host.frame = window.contentView!.bounds
        host.autoresizingMask = [.width, .height]
        window.contentView!.addSubview(host)
        window.orderFront(nil)
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(400))
            var results: [[String: Any]] = []
            for width: CGFloat in [900, 650, 1200, 900] {
                window.setContentSize(NSSize(width: width, height: 650))
                window.contentView?.layoutSubtreeIfNeeded()
                try? await Task.sleep(for: .milliseconds(100))
                if let textView = descendants(host).compactMap({ $0 as? NSTextView }).first,
                   let container = textView.textContainer, let layout = textView.layoutManager {
                    layout.ensureLayout(for: container)
                    var fragments = 0
                    layout.enumerateLineFragments(forGlyphRange: NSRange(location: 0, length: layout.numberOfGlyphs)) { _,_,_,_,_ in fragments += 1 }
                    let used = layout.usedRect(for: container)
                    results.append(["requestedWidth": width, "windowWidth": window.frame.width, "hostWidth": host.frame.width,
                        "editorWidth": textView.enclosingScrollView?.frame.width ?? -1,
                        "clipWidth": textView.enclosingScrollView?.contentSize.width ?? -1,
                        "textViewWidth": textView.frame.width, "containerWidth": container.containerSize.width,
                        "widthTracksTextView": container.widthTracksTextView,
                        "horizontallyResizable": textView.isHorizontallyResizable,
                        "usedWidth": used.width, "lineFragments": fragments,
                        "textUnchanged": textView.string == content,
                        "remainingWidthForSidebar": host.bounds.width - textView.enclosingScrollView!.convert(textView.enclosingScrollView!.bounds, to: host).maxX])
                }
            }
            let output = URL(fileURLWithPath: CommandLine.arguments[1])
            try! JSONSerialization.data(withJSONObject: results, options: [.prettyPrinted, .sortedKeys]).write(to: output)
        }
        app.run()
    }

    @MainActor static func descendants(_ view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap { descendants($0) }
    }
}

private struct ProbeRoot: View {
    let item: TextItem
    @ObservedObject var storage: DataStorage

    var body: some View {
        HSplitView {
            TextDetailContentView(textItem: item).environmentObject(storage).frame(minWidth: 300)
            Text("Sidebar marker").frame(width: 300).frame(maxHeight: .infinity)
        }
        .frame(minWidth: 500, minHeight: 500)
        .frame(idealWidth: 700, idealHeight: 550)
    }
}
