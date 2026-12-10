import Foundation
import SwiftUI

/// 保存文案的原始模板或错误对象，在显示时解析当前语言。
struct LocalizedMessage: LocalizedError, ExpressibleByStringLiteral, ExpressibleByStringInterpolation {
    typealias StringInterpolation = String.LocalizationValue.StringInterpolation

    private enum Content: Sendable {
        case text(String.LocalizationValue)
        case error(any Error, prefix: String?)
    }

    private let content: Content
    let isEmpty: Bool

    init(stringLiteral value: String) {
        content = .text(String.LocalizationValue(stringLiteral: value))
        isEmpty = value.isEmpty
    }

    init(stringInterpolation: StringInterpolation) {
        content = .text(String.LocalizationValue(stringInterpolation: stringInterpolation))
        isEmpty = false
    }

    init(_ error: any Error, prefix: String? = nil) {
        content = .error(error, prefix: prefix)
        isEmpty = false
    }

    func string(locale: Locale? = nil) -> String {
        switch content {
        case .text(let value):
            return Localization.value(value, locale: locale)
        case .error(let error, let prefix):
            let detail = (error as? LocalizedMessage)?.string(locale: locale)
                ?? ErrorLocalization.message(ErrorLocalization.canonical(error), locale: locale)
            guard let prefix else { return detail }
            return String(format: Localization.string(prefix, locale: locale), detail)
        }
    }

    var errorDescription: String? { string() }
}

struct LocalizedMessageText: View {
    @Environment(\.locale) private var locale
    let message: LocalizedMessage

    init(_ message: LocalizedMessage) { self.message = message }

    var body: some View {
        Text(verbatim: message.string(locale: locale))
    }
}
