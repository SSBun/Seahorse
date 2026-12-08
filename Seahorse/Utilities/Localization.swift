import Foundation

/// 为 AppKit 和服务提示按当前应用语言查找文案；SwiftUI 固定文案直接使用本地化键。
enum Localization {
    private static let bundles: [AppLanguage: Bundle] = Dictionary(uniqueKeysWithValues:
        AppLanguage.allCases.compactMap { language in
            guard let path = Bundle.main.path(forResource: language.code, ofType: "lproj"),
                  let bundle = Bundle(path: path) else { return nil }
            return (language, bundle)
        }
    )

    static var language: AppLanguage {
        if let saved = UserDefaults.standard.string(forKey: "app_language"),
           let language = AppLanguage(rawValue: saved) {
            return language
        }
        return AppLanguage.matching(Locale.preferredLanguages.first ?? "en")
    }

    static func string(_ key: String, locale: Locale? = nil) -> String {
        let selected = locale.map { AppLanguage.matching($0.identifier) } ?? language
        guard let bundle = bundles[selected] ?? bundles[.english] else { return key }
        return bundle.localizedString(forKey: key, value: key, table: "Localizable")
    }

    static func value(_ value: String.LocalizationValue, locale: Locale? = nil) -> String {
        let selected = locale.map { AppLanguage.matching($0.identifier) } ?? language
        return String(
            localized: value,
            bundle: bundles[selected] ?? bundles[.english] ?? .main,
            locale: locale ?? Locale(identifier: selected.code)
        )
    }

    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: string(key), locale: Locale(identifier: language.code), arguments: arguments)
    }
}
