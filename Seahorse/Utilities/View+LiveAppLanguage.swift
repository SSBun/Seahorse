import SwiftUI

/// 已呈现的 sheet/popover 需要自己观察语言，避免只继承呈现时的环境快照。
private struct LiveAppLanguage: ViewModifier {
    @ObservedObject private var languageManager = LanguageManager.shared

    func body(content: Content) -> some View {
        content.environment(\.locale, languageManager.locale)
    }
}

extension View {
    func liveAppLanguage() -> some View {
        modifier(LiveAppLanguage())
    }
}
