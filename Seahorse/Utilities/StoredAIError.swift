import Foundation

/// 保存应用错误的稳定身份和原始参数，避免将某次显示语言写入历史。
struct StoredAIError: Codable, Sendable {
    enum Code: String, Codable, CaseIterable, Sendable {
        case invalidURL, invalidResponse, missingAPIKey, missingProvider, missingBaseURL
        case networkError, apiError, webFetchError
    }

    let code: Code
    let detail: String?

    init(_ error: AIError) {
        let value: (Code, String?)
        switch error {
        case .invalidURL(let url): value = (.invalidURL, url)
        case .invalidResponse: value = (.invalidResponse, nil)
        case .missingAPIKey: value = (.missingAPIKey, nil)
        case .missingProvider: value = (.missingProvider, nil)
        case .missingBaseURL: value = (.missingBaseURL, nil)
        case .networkError(let error): value = (.networkError, ErrorLocalization.canonical(error))
        case .apiError(let message): value = (.apiError, message)
        case .webFetchError(let message): value = (.webFetchError, message)
        }
        self.init(code: value.0, detail: value.1)
    }

    private init(code: Code, detail: String?) {
        self.code = code
        self.detail = detail
    }

    func message(locale: Locale? = nil) -> String {
        let template = template(locale: locale)
        guard let detail else { return template }
        let translated = code == .invalidURL ? detail : ErrorLocalization.message(detail, locale: locale)
        return String(format: template, locale: locale ?? Locale(identifier: Localization.language.code), translated)
    }

    func template(locale: Locale? = nil) -> String {
        let key: String
        switch code {
        case .invalidURL: key = "Invalid API URL: '%@'. Must be a valid URL (e.g., https://api.openai.com/v1)"
        case .invalidResponse: key = "Invalid response from API"
        case .missingAPIKey: key = "API key is not configured. Please set it in Settings > AI"
        case .missingProvider: key = "Add or select a provider in Settings > AI."
        case .missingBaseURL: key = "Base URL is not configured"
        case .networkError: key = "Network error: %@"
        case .apiError: key = "API error: %@"
        case .webFetchError: key = "Failed to fetch web content: %@"
        }
        return Localization.string(key, locale: locale)
    }

    /// 旧记录仍保留原始字符串；仅恢复与已知应用模板完整匹配的错误。
    static func recoverLegacy(_ text: String) -> StoredAIError? {
        for code in Code.allCases {
            for language in AppLanguage.allCases {
                let template = StoredAIError(code: code, detail: nil)
                    .message(locale: Locale(identifier: language.code))
                    .replacingOccurrences(of: "%1$@", with: "%@")
                let parts = template.components(separatedBy: "%@")
                if parts.count == 1, text == template {
                    return StoredAIError(code: code, detail: nil)
                }
                if parts.count == 2, text.hasPrefix(parts[0]), text.hasSuffix(parts[1]),
                   text.count >= parts[0].count + parts[1].count {
                    let start = text.index(text.startIndex, offsetBy: parts[0].count)
                    let end = text.index(text.endIndex, offsetBy: -parts[1].count)
                    return StoredAIError(code: code, detail: String(text[start..<end]))
                }
            }
        }
        return nil
    }
}
