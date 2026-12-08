#if os(macOS)
import AppKit
import SwiftUI

/// 为已打开的辅助窗口同步标题，保留窗口和内容视图的身份。
struct LocalizedWindowTitle: NSViewRepresentable {
    @Environment(\.locale) private var locale
    let key: String

    init(_ key: String) { self.key = key }

    func makeNSView(context: Context) -> TitleView {
        TitleView(frame: .zero)
    }

    func updateNSView(_ view: TitleView, context: Context) {
        view.title = Localization.string(key, locale: locale)
        view.window?.title = view.title
    }

    final class TitleView: NSView {
        var title = ""

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if !title.isEmpty { window?.title = title }
        }
    }
}
#endif
