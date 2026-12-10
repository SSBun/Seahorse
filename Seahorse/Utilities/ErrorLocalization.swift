import Foundation

/// 在显示时翻译已知的应用错误；未知的服务端原文保持不变。
enum ErrorLocalization {
    private static let networkReasons: [Int: String] = [
        NSURLErrorBadURL: "Invalid URL",
        NSURLErrorUnsupportedURL: "Unsupported protocol",
        NSURLErrorTimedOut: "The request timed out.",
        NSURLErrorCannotFindHost: "The server could not be found.",
        NSURLErrorCannotConnectToHost: "Could not connect to the server.",
        NSURLErrorNetworkConnectionLost: "The network connection was lost.",
        NSURLErrorDNSLookupFailed: "The server could not be found.",
        NSURLErrorNotConnectedToInternet: "You are not connected to the internet.",
        NSURLErrorBadServerResponse: "The server returned an invalid response.",
        NSURLErrorSecureConnectionFailed: "A secure connection could not be established (TLS).",
        NSURLErrorServerCertificateHasBadDate: "The server certificate is invalid or expired.",
        NSURLErrorServerCertificateUntrusted: "The server certificate is not trusted.",
        NSURLErrorServerCertificateHasUnknownRoot: "The server certificate is not trusted.",
        NSURLErrorServerCertificateNotYetValid: "The server certificate is not yet valid.",
        NSURLErrorCancelled: "The request was cancelled."
    ]

    private static let legacyReasons: [String: String] = [
        "The URL format is invalid": "Invalid URL",
        "Only HTTP/HTTPS URLs are supported": "Only HTTP and HTTPS URLs are supported.",
        "The server did not return an HTTP response": "The server did not return an HTTP response.",
        "Non-HTTP Response": "The server did not return an HTTP response.",
        "The request timed out": "The request timed out.",
        "The server could not be found": "The server could not be found.",
        "Unable to connect to the server": "Could not connect to the server.",
        "Network connection was lost": "The network connection was lost.",
        "Not connected to the internet": "You are not connected to the internet.",
        "The Internet connection appears to be offline.": "You are not connected to the internet.",
        "Secure connection failed": "A secure connection could not be established (TLS).",
        "SSL Error": "A secure connection could not be established (TLS).",
        "Certificate Error": "The server certificate is not trusted.",
        "Server certificate is not trusted": "The server certificate is not trusted."
    ]

    static func canonical(_ error: any Error) -> String {
        if let error = error as? AIError {
            let stored = StoredAIError(error)
            let locale = Locale(identifier: "en")
            let template = stored.template(locale: locale)
            // 保存原始参数；显示阶段才能将HTTP状态等动态原因本地化。
            guard let detail = stored.detail else { return template }
            return String(format: template, locale: locale, detail)
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain, let key = networkReasons[nsError.code] {
            return key
        }
        return error.localizedDescription
    }

    static func message(_ text: String, locale: Locale? = nil) -> String {
        resolve(text, locale: locale, depth: 0)
    }

    private static func resolve(_ text: String, locale: Locale?, depth: Int) -> String {
        // 限制旧字符串中嵌套模板的解析深度。
        guard depth < 8 else { return text }
        if let key = legacyReasons[text] { return Localization.string(key, locale: locale) }
        if text.range(of: #"^(Authentication Required|Access Restricted|Not Found|Gone|Rate Limited|Client Response|Server Error|Unexpected HTTP Status) \([0-9]{3}\)$"#, options: .regularExpression) != nil,
           let number = text.range(of: #"[0-9]{3}"#, options: .regularExpression) {
            let status = String(text[number])
            if text.hasPrefix("Unexpected HTTP Status") {
                return String(format: Localization.string("Unexpected HTTP status (%lld).", locale: locale), Int64(status) ?? 0)
            }
            return resolve("HTTP \(status): ", locale: locale, depth: depth + 1)
        }
        if let stored = StoredAIError.recoverLegacy(text) {
            let template = stored.template(locale: locale)
            guard let detail = stored.detail else { return template }
            let translated = stored.code == .invalidURL
                ? detail
                : resolve(detail, locale: locale, depth: depth + 1)
            return String(format: template, locale: locale ?? Locale(identifier: Localization.language.code), translated)
        }
        if text.hasPrefix("HTTP "), let separator = text.firstIndex(of: ":"),
           let status = Int(text[text.index(text.startIndex, offsetBy: 5)..<separator]),
           (100...599).contains(status) {
            let key: String
            switch status {
            case 401: key = "Authentication is required (HTTP %lld)."
            case 403: key = "Access was denied (HTTP %lld)."
            case 404: key = "The page was not found (HTTP %lld)."
            case 410: key = "The page is no longer available (HTTP %lld)."
            case 429: key = "Too many requests. Please try again later (HTTP %lld)."
            case 500...599: key = "The server encountered an error (HTTP %lld)."
            default: key = "The request failed (HTTP %lld)."
            }
            return String(format: Localization.string(key, locale: locale), Int64(status))
        }
        // 兼容旧版本存储的 Foundation 通用错误，以及截图中的 TLS 原因。
        if text == "A TLS error caused the secure connection to fail." {
            return Localization.string("A secure connection could not be established (TLS).", locale: locale)
        }
        if let range = text.range(of: #"^(?:The operation couldn[’']t be completed\.|未能完成操作。)\s*\(NSURLErrorDomain (?:error |错误[ -]?)(-?\d+)[.。]?\)$"#, options: .regularExpression) {
            let fragment = String(text[range])
            if let codeRange = fragment.range(of: #"-\d+"#, options: .regularExpression),
               let code = Int(fragment[codeRange]), let key = networkReasons[code] {
                return Localization.string(key, locale: locale)
            }
        }
        return Localization.string(text, locale: locale)
    }
}
