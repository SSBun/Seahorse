import Foundation

/// 固定错误键在显示时翻译，避免把当前语言固化进书签失败记录。
enum WebPageAccessError: String, LocalizedError, Sendable {
    case verificationRequired = "This website requires browser verification."
    case accessRestricted = "This website denied direct access. Open the page to verify access or sign in."
    case verificationIncomplete = "Verification is still required. Complete it before using this page."
    case differentWebsite = "Return to the original website before using this page."
    case pageChanged = "The webpage changed while it was being read. Try again."
    case pageUnavailable = "The webpage is still returning an error."
    case unsupportedURL = "Only HTTP and HTTPS URLs are supported."
    case emptyPage = "The webpage has no readable content yet."
    case sourceChanged = "The loaded page does not match the bookmark URL."

    var errorDescription: String? { rawValue }

    var offersBrowserVerification: Bool {
        self == .verificationRequired || self == .accessRestricted
    }
}

/// HTTP抓取和用户选择的网页快照共用的访问检查，不负责自动完成验证。
enum WebPageAccess {
    static func check(response: HTTPURLResponse, data: Data) throws {
        let mitigation = response.value(forHTTPHeaderField: "cf-mitigated")?
            .trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let prefix = String(decoding: data.prefix(16_384), as: UTF8.self)
        if mitigation == "challenge" || isVerificationPage(html: prefix) {
            throw WebPageAccessError.verificationRequired
        }
        if response.statusCode == 403 {
            throw WebPageAccessError.accessRestricted
        }
    }

    static func isVerificationPage(html: String, title: String? = nil) -> Bool {
        let prefix = String(decoding: html.utf8.prefix(16_384), as: UTF8.self).lowercased()
        guard prefix.contains("window._cf_chl_opt")
                || prefix.contains("/cdn-cgi/challenge-platform/") else { return false }
        let pageTitle: String
        if let title {
            pageTitle = title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        } else if let start = prefix.range(of: "<title"),
                  let open = prefix[start.upperBound...].firstIndex(of: ">"),
                  let close = prefix.range(of: "</title>", range: prefix.index(after: open)..<prefix.endIndex) {
            pageTitle = String(prefix[prefix.index(after: open)..<close.lowerBound])
                .trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            return false
        }
        return isVerificationTitle(pageTitle)
    }

    static func isVerificationTitle(_ title: String) -> Bool {
        let value = title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return ["just a moment...", "just a moment…", "just a moment", "attention required! | cloudflare",
                "verify you are human", "checking your browser", "security verification"].contains(value)
    }

    static func isWebURL(_ url: URL) -> Bool {
        ["http", "https"].contains(url.scheme?.lowercased() ?? "") && url.host != nil
    }

    static func sameWebsite(_ lhs: URL, _ rhs: URL) -> Bool {
        func host(_ url: URL) -> String? {
            guard var value = url.host?.lowercased() else { return nil }
            if value.hasPrefix("www.") { value.removeFirst(4) }
            return value
        }
        return isWebURL(lhs) && isWebURL(rhs) && host(lhs) == host(rhs)
    }

    /// 允许常见的https升级和www规范化，但不把同站点其他文章当作原书签。
    static func samePage(_ lhs: URL, _ rhs: URL) -> Bool {
        guard sameWebsite(lhs, rhs),
              let left = URLComponents(url: lhs, resolvingAgainstBaseURL: true),
              let right = URLComponents(url: rhs, resolvingAgainstBaseURL: true) else { return false }
        func port(_ components: URLComponents) -> Int? {
            if components.scheme?.lowercased() == "http", components.port == 80 { return nil }
            if components.scheme?.lowercased() == "https", components.port == 443 { return nil }
            return components.port
        }
        let leftPath = left.percentEncodedPath.isEmpty ? "/" : left.percentEncodedPath
        let rightPath = right.percentEncodedPath.isEmpty ? "/" : right.percentEncodedPath
        return leftPath == rightPath && left.percentEncodedQuery == right.percentEncodedQuery
            && port(left) == port(right)
    }

    static func sameSource(_ lhs: URL, _ rhs: URL) -> Bool {
        guard var left = URLComponents(url: lhs, resolvingAgainstBaseURL: true),
              var right = URLComponents(url: rhs, resolvingAgainstBaseURL: true) else { return false }
        left.fragment = nil
        right.fragment = nil
        return left.url == right.url
    }
}

/// 仅在用户显式选择使用网页后传给解析会话；不含cookie、表单或完整DOM。
struct VerifiedWebPage: Sendable {
    let requestedURL: URL
    let url: URL
    let title: String
    let content: String
    let metadataHTML: String
    let showsVerification: Bool
    /// 由原生主框架导航确认的最终源地址，不从网页JSON接收。
    let resolvedSourceURL: URL

    init(requestedURL: URL, url: URL, title: String, content: String, metadataHTML: String,
         showsVerification: Bool, resolvedSourceURL: URL? = nil) {
        self.requestedURL = requestedURL
        self.url = url
        self.title = title
        self.content = content
        self.metadataHTML = metadataHTML
        self.showsVerification = showsVerification
        self.resolvedSourceURL = resolvedSourceURL ?? requestedURL
    }

    func validate(for sourceURL: URL) throws {
        guard WebPageAccess.sameSource(requestedURL, sourceURL) else {
            throw WebPageAccessError.sourceChanged
        }
        guard WebPageAccess.isWebURL(url) else { throw WebPageAccessError.unsupportedURL }
        guard WebPageAccess.sameWebsite(requestedURL, url) else { throw WebPageAccessError.differentWebsite }
        guard WebPageAccess.sameWebsite(requestedURL, resolvedSourceURL),
              WebPageAccess.samePage(resolvedSourceURL, url) else { throw WebPageAccessError.sourceChanged }
        guard !showsVerification,
              !WebPageAccess.isVerificationPage(html: metadataHTML, title: title) else {
            throw WebPageAccessError.verificationIncomplete
        }
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw WebPageAccessError.emptyPage
        }
    }

    func metadata() throws -> WebMetadata {
        try validate(for: requestedURL)
        return WebMetadataParser.parse(metadataHTML, baseURL: url)
    }
}
