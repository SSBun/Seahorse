import SwiftUI

/// 保留本地化键，由各视图的 locale 环境即时解析，不缓存翻译后的字符串。
@MainActor
enum L10n {
    static let add: LocalizedStringKey = "Add"
    static let cancel: LocalizedStringKey = "Cancel"
    static let delete: LocalizedStringKey = "Delete"
    static let edit: LocalizedStringKey = "Edit"
    static let ok: LocalizedStringKey = "OK"
    static let save: LocalizedStringKey = "Save Changes"
    static let reset: LocalizedStringKey = "Reset"
    static let export: LocalizedStringKey = "Export"
    static let `import`: LocalizedStringKey = "Import"
    static let addBookmark: LocalizedStringKey = "Add Bookmark"
    static let allBookmarks: LocalizedStringKey = "All Bookmarks"
    static let favorites: LocalizedStringKey = "Favorites"
    static let aiParsed: LocalizedStringKey = "AI Parsed"
    static let basic: LocalizedStringKey = "Basic"
    static let category: LocalizedStringKey = "Category"
    static let tag: LocalizedStringKey = "Tag"
    static let tags: LocalizedStringKey = "Tags"
    static let appLanguage: LocalizedStringKey = "App Language"
    static let appLanguageHint: LocalizedStringKey = "Language changes apply immediately to all windows."
    static let aiParsingLanguage: LocalizedStringKey = "AI Parsing Language"
    static let aiParsingLanguageHint: LocalizedStringKey = "AI will generate summaries and suggestions in this language"
    static let primaryColor: LocalizedStringKey = "Primary Color"
    static let appearance: LocalizedStringKey = "Appearance"
    static let cardStyle: LocalizedStringKey = "Card Style"
    static let startup: LocalizedStringKey = "Startup"
    static let launchAtLogin: LocalizedStringKey = "Launch at Login"
    static let launchAtLoginHint: LocalizedStringKey = "Automatically start Seahorse when you log in to macOS"
    static let preferenceFolder: LocalizedStringKey = "Data Folder"
    static let changeDots: LocalizedStringKey = "Change..."
    static let resetToDefaultLocation: LocalizedStringKey = "Reset to default location"
    static let storeBookmarksHint: LocalizedStringKey = "Store all data (bookmarks, images, settings) in this location"
    static let dataManagement: LocalizedStringKey = "Data Management"
    static let exportHint: LocalizedStringKey = "Export creates a folder with the same structure as Preference Folder. You can use this for migration or backup."
    static let title: LocalizedStringKey = "Title"
    static let url: LocalizedStringKey = "URL"
    static let summary: LocalizedStringKey = "Summary"
    static let added: LocalizedStringKey = "Added"
    static let openInBrowser: LocalizedStringKey = "Open in Browser"
    static let copyURL: LocalizedStringKey = "Copy URL"
    static let openURL: LocalizedStringKey = "Open URL"
    static let checkBrokenBookmarks: LocalizedStringKey = "Check for Broken Bookmarks"
    static let viewDiagnosticProgress: LocalizedStringKey = "View Diagnostic Progress"
}

extension Category {
    private var localizationKey: String? {
        switch name {
        case "All Bookmarks", "Favorites": name
        case "None": "Unclassified"
        default: nil
        }
    }

    var displayTitle: Text {
        if let localizationKey { return Text(LocalizedStringKey(localizationKey)) }
        return Text(verbatim: name)
    }

    func displayName(locale: Locale) -> String {
        localizationKey.map { Localization.string($0, locale: locale) } ?? name
    }
}
