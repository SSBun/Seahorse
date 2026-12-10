import AppKit
import SwiftUI
@testable import Seahorse

@main
struct WebAccessPreview {
    @MainActor static func main() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        // 独立bundle和内存数据库；不写真实资料库，不启用自动解析。
        UserDefaults.standard.set("简体中文", forKey: "app_language")
        UserDefaults.standard.set(false, forKey: "autoParsingEnabled")
        StoragePathManager.shared.customPath = FileManager.default.temporaryDirectory
            .appendingPathComponent("seahorse-web-access-preview-data").path
        let database = MockDatabase()
        try database.saveCategory(Seahorse.Category(name: "None", icon: "folder", color: .blue))
        let storage = DataStorage(database: database)
        let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 600, height: 700),
            styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.title = "Seahorse Web Access Preview"
        window.contentView = NSHostingView(rootView: AddBookmarkView()
            .environmentObject(storage).environment(\.locale, Locale(identifier: "zh-Hans")))
        window.orderFront(nil)
        app.run()
    }
}
