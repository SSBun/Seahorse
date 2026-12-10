import AppKit
import SwiftUI
@testable import Seahorse

@MainActor
private final class ProbeInteractionLog {
    let url: URL
    private(set) var rows: [[String: Any]] = []
    init(url: URL) { self.url = url }
    func append(_ value: [String: Any]) {
        rows.append(value)
        try! JSONSerialization.data(withJSONObject:rows,options:[.prettyPrinted,.sortedKeys]).write(to:url)
    }
}

@main
struct ActualDetailProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        let isolatedParent = URL(fileURLWithPath: "/tmp/seahorse-actual-text-detail-probe-data", isDirectory:true)
        try! FileManager.default.createDirectory(at:isolatedParent,withIntermediateDirectories:true)
        let bookmarkData = try! isolatedParent.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
        UserDefaults.standard.set(bookmarkData,forKey:"seahorse.storage.bookmarkData")
        let expectedRoot = isolatedParent.resolvingSymlinksInPath().appendingPathComponent("Seahorse",isDirectory:true)
        StoragePathManager.shared.customPath = expectedRoot.path
        let actualRoot = StorageManager.shared.getStorageRoot().resolvingSymlinksInPath().standardizedFileURL
        // 必须先验证真正的存储层；失败时不得初始化DataStorage或写入任何条目。
        try! FileManager.default.createDirectory(at:expectedRoot,withIntermediateDirectories:true)
        let expectedAttributes = try! FileManager.default.attributesOfItem(atPath:expectedRoot.path)
        let actualAttributes = try! FileManager.default.attributesOfItem(atPath:actualRoot.path)
        let sameDirectory = (expectedAttributes[.systemNumber] as? NSNumber) == (actualAttributes[.systemNumber] as? NSNumber)
            && (expectedAttributes[.systemFileNumber] as? NSNumber) == (actualAttributes[.systemFileNumber] as? NSNumber)
        guard sameDirectory else { fatalError("Storage isolation failed: actual=\(actualRoot.path), expected=\(expectedRoot.path)") }
        let isolation: [String:Any] = ["expectedRoot":expectedRoot.path,"actualRoot":actualRoot.path,"sameFilesystemDirectory":sameDirectory,"guardPassedBeforeDataStorage":true]
        try! JSONSerialization.data(withJSONObject:isolation,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[1]).deletingLastPathComponent().appendingPathComponent("storage-isolation.json"))
        let storage = DataStorage.shared
        let text = "# Heading\n\n" + String(repeating: "A long paragraph must stay inside the editor and keep the sidebar visible. 中文混排与超长网址 https://example.com/path/ ", count: 25) + "\n\n```swift\nlet address = \"https://example.com/" + String(repeating: "unbrokenpath", count: 70) + "\"\n```"
        let item = TextItem(content: text, categoryId: storage.categories[0].id)
        storage.addItem(AnyCollectionItem(item))
        let state = ItemDetailState()
        state.showItem(item.id, source: "isolated-text-detail-probe")
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            guard let window = app.windows.first(where: { $0.identifier?.rawValue == "item-detail" }) else { return }
            var results: [[String: Any]] = []
            let label = window.contentView!.subviews.compactMap { $0 as? NSTextField }.first!
            let labelMetrics: [String: Any] = ["textCount":label.stringValue.count,"horizontalCompressionResistance":label.contentCompressionResistancePriority(for:.horizontal).rawValue,"intrinsicWidth":label.intrinsicContentSize.width]
            try! JSONSerialization.data(withJSONObject: labelMetrics,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[1]).deletingLastPathComponent().appendingPathComponent("label-after-fix.json"))
            for width: CGFloat in [0, 900, 601, 650, 1200, 900] {
                if width > 0 { window.setContentSize(NSSize(width: width, height: 650)) }
                window.contentView?.layoutSubtreeIfNeeded()
                try? await Task.sleep(for: .milliseconds(150))
                let views = descendants(window.contentView!)
                let textView = views.compactMap { $0 as? NSTextView }.first!
                let layout = textView.layoutManager!
                layout.ensureLayout(for: textView.textContainer!)
                var lineFragments = 0
                layout.enumerateLineFragments(forGlyphRange:NSRange(location:0,length:layout.numberOfGlyphs)) { _,_,_,_,_ in lineFragments += 1 }
                let host = views.first { String(describing: type(of: $0)).contains("NSHostingView") }
                results.append(["requestedWidth":width,"windowWidth":window.frame.width,"contentMinWidth":window.contentMinSize.width,
                    "hostWidth":host?.frame.width ?? -1,"hostFittingWidth":host?.fittingSize.width ?? -1,
                    "editorWidth":textView.enclosingScrollView?.frame.width ?? -1,
                    "containerWidth":textView.textContainer!.containerSize.width,
                    "usedWidth":layout.usedRect(for: textView.textContainer!).width,"lineFragments":lineFragments,"textUnchanged":textView.string == text,
                    "textViewRightWithinWindow":textView.enclosingScrollView!.convert(textView.enclosingScrollView!.bounds,to:window.contentView!).maxX <= window.contentView!.bounds.width - 299])
            }
            let output = URL(fileURLWithPath:CommandLine.arguments[1])
            try! JSONSerialization.data(withJSONObject: results,options:[.prettyPrinted,.sortedKeys]).write(to:output)
            let interactions = ProbeInteractionLog(url: output.deletingLastPathComponent().appendingPathComponent("interaction-results.json"))
            @MainActor func editor() -> NSTextView { descendants(window.contentView!).compactMap { $0 as? NSTextView }.first! }
            let suffix = "\n编辑保存验证 ✅"
            editor().insertText(suffix,replacementRange:NSRange(location:(editor().string as NSString).length,length:0))
            try? await Task.sleep(for:.milliseconds(450))
            let edited = text + suffix
            interactions.append(["case":"debounced-edit-save","passed":storage.item(for:item.id)?.asTextItem?.content == edited])
            let short = TextItem(content:"Short note 短文本",categoryId:item.categoryId)
            storage.addItem(AnyCollectionItem(short))
            state.showItem(short.id,source:"probe-switch-short")
            try? await Task.sleep(for:.milliseconds(150))
            interactions.append(["case":"switch-short","passed":editor().string == short.content,"windowWidth":window.frame.width])
            let bookmark = Bookmark(title:String(repeating:"Long bookmark title ",count:30),url:"about:blank#\(UUID().uuidString)",categoryId:item.categoryId,isParsed:true,metadata:WebMetadata(title:"Local blank fixture",url:"about:blank"))
            try! storage.addBookmark(bookmark)
            state.showItem(bookmark.id,source:"probe-switch-bookmark")
            try? await Task.sleep(for:.milliseconds(200))
            interactions.append(["case":"long-bookmark-title","passed":state.currentItemId == bookmark.id && window.frame.width <= 1200,"windowWidth":window.frame.width])
            let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:2,pixelsHigh:2,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
            let imagePath = actualRoot.appendingPathComponent("fixture.png").path
            try! bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:imagePath))
            let image = ImageItem(imagePath:imagePath,categoryId:item.categoryId,imageSize:CGSize(width:2,height:2))
            storage.addItem(AnyCollectionItem(image))
            state.showItem(image.id,source:"probe-switch-image")
            try? await Task.sleep(for:.milliseconds(150))
            interactions.append(["case":"switch-image","passed":state.currentItemId == image.id && window.frame.width <= 1200,"windowWidth":window.frame.width])
            state.showItem(item.id,source:"probe-switch-back")
            try? await Task.sleep(for:.milliseconds(150))
            interactions.append(["case":"switch-back-keeps-edit","passed":editor().string == edited,"windowWidth":window.frame.width])
            window.appearance = NSAppearance(named:.aqua)
            try? await Task.sleep(for:.milliseconds(100))
            interactions.append(["case":"light-appearance-keeps-text","passed":editor().string == edited])
            window.appearance = NSAppearance(named:.darkAqua)
            try? await Task.sleep(for:.milliseconds(100))
            interactions.append(["case":"dark-appearance-keeps-text","passed":editor().string == edited])
            let closingSuffix = "\n关闭前保存"
            editor().insertText(closingSuffix,replacementRange:NSRange(location:(editor().string as NSString).length,length:0))
            window.close()
            try? await Task.sleep(for:.milliseconds(100))
            interactions.append(["case":"close-flushes-pending-edit","passed":storage.item(for:item.id)?.asTextItem?.content == edited + closingSuffix])
            state.showItem(item.id,source:"probe-reopen")
            try? await Task.sleep(for:.milliseconds(150))
            interactions.append(["case":"reopen-keeps-text","passed":window.isVisible && editor().string == edited + closingSuffix,"windowWidth":window.frame.width])
            if CommandLine.arguments.contains("--light") { window.appearance = NSAppearance(named:.aqua) }
            try! JSONSerialization.data(withJSONObject:interactions.rows,options:[.prettyPrinted,.sortedKeys]).write(to:output.deletingLastPathComponent().appendingPathComponent("interaction-results.json"))
        }
        withExtendedLifetime(state) { app.run() }
    }
    @MainActor static func descendants(_ view: NSView) -> [NSView] { [view]+view.subviews.flatMap { descendants($0) } }
}
