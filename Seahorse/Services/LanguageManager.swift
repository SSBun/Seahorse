import Foundation
import SwiftUI

@MainActor
final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    @Published var appLanguage: AppLanguage {
        didSet {
            guard oldValue != appLanguage else { return }
            persistSelection()
            #if os(macOS)
            MainMenuLocalization.shared.refresh()
            DispatchQueue.main.async { MainMenuLocalization.shared.refresh() }
            #endif
        }
    }

    var locale: Locale { Locale(identifier: appLanguage.code) }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "app_language")
        appLanguage = saved.flatMap(AppLanguage.init(rawValue:))
            ?? AppLanguage.matching(Locale.preferredLanguages.first ?? "en")
        persistSelection()
        #if os(macOS)
        MainMenuLocalization.shared.start()
        #endif
    }

    private func persistSelection() {
        UserDefaults.standard.set(appLanguage.rawValue, forKey: "app_language")
        // 为下次启动保留系统框架的初始语言；本次切换由 locale 和原生控件更新即时完成。
        UserDefaults.standard.set([appLanguage.code], forKey: "AppleLanguages")
    }
}
