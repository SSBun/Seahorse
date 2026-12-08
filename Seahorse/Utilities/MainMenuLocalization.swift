#if os(macOS)
import AppKit
import Combine

/// 更新原生菜单文案，保留菜单对象、action、启用状态与用户数据标题。
@MainActor
final class MainMenuLocalization {
    static let shared = MainMenuLocalization()

    private var observers = Set<AnyCancellable>()
    private var isRefreshing = false
    private var refreshScheduled = false
    private let actionKeys = [
        "hideOtherApplications:": "Hide Others", "unhideAllApplications:": "Show All",
        "performClose:": "Close", "performMiniaturize:": "Minimize", "performZoom:": "Zoom",
        "arrangeInFront:": "Bring All to Front", "cut:": "Cut", "copy:": "Copy", "paste:": "Paste",
        "delete:": "Delete", "selectAll:": "Select All", "orderFrontCharacterPalette:": "Emoji & Symbols"
    ]
    private let standardTextActions: Set<String> = [
        "checkSpelling:", "showGuessPanel:", "toggleContinuousSpellChecking:", "toggleGrammarChecking:",
        "toggleAutomaticSpellingCorrection:", "toggleSmartInsertDelete:", "toggleAutomaticQuoteSubstitution:",
        "toggleAutomaticDashSubstitution:", "toggleAutomaticLinkDetection:", "toggleAutomaticDataDetection:",
        "toggleAutomaticTextReplacement:", "orderFrontSubstitutionsPanel:", "uppercaseWord:", "lowercaseWord:",
        "capitalizeWord:", "startSpeaking:", "stopSpeaking:", "showPreviousTab:", "showNextTab:",
        "moveTabToNewWindow:", "mergeAllWindows:", "toggleTabBar:", "toggleTabOverview:"
    ]
    private let menuKeys = [
        "File", "Edit", "View", "Window", "Help", "Format", "Text", "Font", "Services",
        "Spelling and Grammar", "Substitutions", "Transformations", "Speech",
        "Settings…", "Settings...", "Check Spelling While Typing", "Check Grammar With Spelling",
        "Correct Spelling Automatically", "Show Spelling and Grammar", "Check Document Now",
        "Smart Copy/Paste", "Smart Quotes", "Smart Dashes", "Smart Links", "Data Detectors",
        "Text Replacement", "Show Substitutions", "Make Upper Case", "Make Lower Case", "Capitalize",
        "Start Speaking", "Stop Speaking", "Show All Tabs", "Show Tab Bar", "Hide Tab Bar",
        "Move Tab to New Window", "Merge All Windows", "Select Previous Tab", "Select Next Tab"
    ]
    private lazy var keysByTitle: [String: String] = {
        var result: [String: String] = [:]
        for key in menuKeys {
            result[key] = key
            for language in AppLanguage.allCases {
                let title = Localization.string(key, locale: Locale(identifier: language.code))
                if result[title] == nil { result[title] = key }
            }
        }
        return result
    }()

    private init() {}

    func start() {
        guard observers.isEmpty else { return }
        let names = [NSMenu.didBeginTrackingNotification, NSMenu.didChangeItemNotification,
                     NSMenu.didAddItemNotification, NSApplication.didBecomeActiveNotification]
        Publishers.MergeMany(names.map { NotificationCenter.default.publisher(for: $0) })
            .sink { [weak self] notification in
                guard let self, !self.isRefreshing else { return }
                if notification.name == NSMenu.didBeginTrackingNotification,
                   let menu = notification.object as? NSMenu {
                    self.refresh(menu: menu)
                } else {
                    self.scheduleRefresh()
                }
            }
            .store(in: &observers)
        scheduleRefresh()
    }

    private func scheduleRefresh() {
        guard !refreshScheduled else { return }
        refreshScheduled = true
        DispatchQueue.main.async {
            self.refreshScheduled = false
            self.refresh()
        }
    }

    func refresh(menu: NSMenu? = nil) {
        guard !isRefreshing, let menu = menu ?? NSApp?.mainMenu else { return }
        var root = menu
        while let parent = root.supermenu { root = parent }
        guard root === NSApp.mainMenu else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        translate(menu)
    }

    private func translate(_ menu: NSMenu) {
        let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Seahorse"
        for item in menu.items where !item.isSeparatorItem {
            if let title = title(for: item, appName: appName) {
                if item.title != title { item.title = title }
                // SwiftUI 的标准菜单可能缓存 AXTitle，单独设置标题还不足以更新辅助功能名称。
                _ = item.accessibilitySetOverrideValue(title, forAttribute: .title)
                item.setAccessibilityTitle(title)
                item.setAccessibilityLabel(title)
            }
            if let submenu = item.submenu {
                if submenu.title != item.title { submenu.title = item.title }
                translate(submenu)
            }
        }
    }

    private func title(for item: NSMenuItem, appName: String) -> String? {
        let action = item.action.map(NSStringFromSelector) ?? ""
        if let key = actionKeys[action] { return Localization.string(key) }
        switch action {
        case "terminate:": return Localization.format("Quit %@", appName)
        case "hide:": return Localization.format("Hide %@", appName)
        case "orderFrontStandardAboutPanel:": return Localization.format("About %@", appName)
        case "showHelp:": return Localization.format("%@ Help", appName)
        case "toggleFullScreen:":
            return Localization.string(NSApp.keyWindow?.styleMask.contains(.fullScreen) == true ? "Exit Full Screen" : "Enter Full Screen")
        case "undo:", "redo:":
            let manager = NSApp.keyWindow?.firstResponder?.undoManager
            let name = action == "undo:" ? manager?.undoActionName : manager?.redoActionName
            let key = action == "undo:" ? "Undo" : "Redo"
            return name.flatMap { $0.isEmpty ? nil : Localization.format(key + " %@", Localization.string($0)) }
                ?? Localization.string(key)
        default:
            if item.keyEquivalent == ",", item.keyEquivalentModifierMask.contains(.command) {
                return Localization.string("Settings…")
            }
            let isStandardSubmenu = item.submenu.map { submenu in
                item.menu === NSApp.mainMenu || submenu === NSApp.servicesMenu || submenu.items.contains { child in
                    let childAction = child.action.map(NSStringFromSelector) ?? ""
                    return standardTextActions.contains(childAction) || actionKeys[childAction] != nil
                }
            } ?? false
            if isStandardSubmenu || standardTextActions.contains(action), let key = keysByTitle[item.title] {
                return Localization.string(key)
            }
            return nil
        }
    }
}
#endif
