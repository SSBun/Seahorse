import AppKit
import SwiftUI
@testable import Seahorse

typealias Category = Seahorse.Category

extension Category {
    var displayTitle: Text {
        switch name {
        case "All Bookmarks": Text("All Bookmarks")
        case "Favorites": Text("Favorites")
        case "None": Text("Unclassified")
        default: Text(verbatim: name)
        }
    }
}

// 仅用于本地界面验证：实际管理视图连接项目的内存数据库，不访问用户资料库。
@main
struct OrganizationPreviewApp: App {
    @StateObject private var storage: DataStorage

    init() {
        let database = MockDatabase()
        for name in ["Favorites", "Github", "None"] {
            try! database.saveCategory(Category(name: name, icon: "folder.fill", color: .blue))
        }
        for index in 1...160 {
            try! database.saveCategory(Category(name: String(format: "Category %03d", index), icon: "folder", color: .blue))
            try! database.saveTag(Tag(name: String(format: "Tag %03d", index), color: .orange))
        }
        _storage = StateObject(wrappedValue: DataStorage(database: database))
    }

    var body: some Scene {
        WindowGroup("Organization Preview") {
            SettingsLink { Text("Open Settings") }
                .padding(40)
        }
        Settings {
            SettingsView()
                .environmentObject(storage)
                .environment(\.locale, Locale(identifier: "en"))
                .preferredColorScheme(CommandLine.arguments.contains("--dark") ? .dark : .light)
        }
    }
}

// 复用的项目模块早于独立本地化任务；预览仅需要英文搜索键。
enum Localization {
    static func string(_ key: String) -> String { key }
}
