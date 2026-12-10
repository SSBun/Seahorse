#if os(macOS)
import SwiftUI
import WebKit

struct WebPageVerificationRequest: Identifiable {
    enum Purpose { case metadata, aiParsing }
    let id = UUID()
    let url: URL
    let purpose: Purpose
}

/// 用户自己完成网站验证，明确选择后才读取页面，不自动点击或提交验证控件。
struct WebPageVerificationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var browser: WebPageVerificationBrowser
    @State private var readTask: Task<Void, Never>?
    @State private var isReading = false
    let onUsePage: (VerifiedWebPage) -> Void

    init(url: URL, onUsePage: @escaping (VerifiedWebPage) -> Void) {
        _browser = StateObject(wrappedValue: WebPageVerificationBrowser(url: url))
        self.onUsePage = onUsePage
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Webpage access").font(.headline)
                    Spacer()
                    if browser.isLoading || isReading { ProgressView().controlSize(.small) }
                    Button("Original page") { browser.openOriginalPage() }.disabled(isReading)
                    Button("Refresh") { browser.reload() }.disabled(isReading)
                    Button("Cancel") { dismiss() }
                }
                Text("Complete any verification or sign-in below, then use the loaded page.")
                    .font(.callout).foregroundStyle(.secondary)
                Text(browser.currentURL?.absoluteString ?? browser.requestedURL.absoluteString)
                    .font(.caption).foregroundStyle(.secondary).textSelection(.enabled).lineLimit(2)
            }
            .padding()

            Divider()
            VerificationWebView(browser: browser)
            Divider()

            HStack(spacing: 12) {
                if let message = browser.message {
                    LocalizedMessageText(message)
                        .font(.callout).foregroundStyle(.red)
                }
                Spacer()
                Button("Use this page", action: readPage)
                    .buttonStyle(.borderedProminent)
                    .disabled(browser.isLoading || isReading)
            }
            .padding()
        }
        .frame(minWidth: 700, idealWidth: 820, minHeight: 520, idealHeight: 640)
        .onDisappear {
            readTask?.cancel()
            browser.stop()
        }
    }

    private func readPage() {
        isReading = true
        readTask = Task {
            defer { isReading = false }
            do {
                let page = try await browser.capturePage()
                try Task.checkCancellation()
                onUsePage(page)
                dismiss()
            } catch is CancellationError {
                return
            } catch {
                browser.message = LocalizedMessage(error)
            }
        }
    }
}

/// WebKit对象仅由这个桥接对象及representable持有，不进入解析或存储层。
@MainActor
final class WebPageVerificationBrowser: NSObject, ObservableObject, WKNavigationDelegate {
    let requestedURL: URL
    @Published private(set) var currentURL: URL?
    @Published private(set) var isLoading = true
    @Published var message: LocalizedMessage?
    private weak var webView: WKWebView?
    private var navigationGeneration = 0
    private var responseStatus: Int?
    private var responseIsChallenge = false
    private var isSourceNavigation = true
    private var resolvedSourceURL: URL

    init(url: URL) {
        requestedURL = url
        resolvedSourceURL = url
        currentURL = url
    }

    func attach(_ webView: WKWebView) {
        self.webView = webView
        webView.navigationDelegate = self
        guard WebPageAccess.isWebURL(requestedURL) else {
            DispatchQueue.main.async {
                self.isLoading = false
                self.message = LocalizedMessage(WebPageAccessError.unsupportedURL)
            }
            return
        }
        webView.load(URLRequest(url: requestedURL))
    }

    func reload() { webView?.reload() }
    func openOriginalPage() { webView?.load(URLRequest(url: requestedURL)) }
    func stop() { webView?.stopLoading() }

    func capturePage() async throws -> VerifiedWebPage {
        guard let webView, !webView.isLoading, !isLoading, let capturedURL = webView.url else {
            throw WebPageAccessError.emptyPage
        }
        guard !responseIsChallenge else { throw WebPageAccessError.verificationIncomplete }
        guard responseStatus.map({ (200...299).contains($0) }) == true else {
            throw WebPageAccessError.pageUnavailable
        }
        let generation = navigationGeneration
        // 隔离世界保留DOM可见性，避免网页覆写JSON等全局函数影响本地读取。
        let json: String = try await withCheckedThrowingContinuation { continuation in
            webView.evaluateJavaScript(Self.captureScript, in: nil, in: .defaultClient) { result in
                switch result {
                case .success(let value):
                    guard let json = value as? String else {
                        continuation.resume(throwing: WebPageAccessError.emptyPage)
                        return
                    }
                    continuation.resume(returning: json)
                case .failure(let error): continuation.resume(throwing: error)
                }
            }
        }
        try Task.checkCancellation()
        guard generation == navigationGeneration, !webView.isLoading, webView.url == capturedURL else {
            throw WebPageAccessError.pageChanged
        }
        let payload = try JSONDecoder().decode(PagePayload.self, from: Data(json.utf8))
        guard let url = URL(string: payload.url), url == capturedURL else {
            throw WebPageAccessError.pageChanged
        }
        let page = VerifiedWebPage(
            requestedURL: requestedURL,
            url: url,
            title: payload.title,
            content: payload.content,
            metadataHTML: payload.metadataHTML,
            showsVerification: payload.challengeMarker && WebPageAccess.isVerificationTitle(payload.title),
            resolvedSourceURL: resolvedSourceURL
        )
        try page.validate(for: requestedURL)
        return page
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        navigationGeneration += 1
        responseStatus = nil
        responseIsChallenge = false
        isLoading = true
        message = nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        currentURL = webView.url
        isLoading = false
        if responseIsChallenge {
            message = LocalizedMessage(WebPageAccessError.verificationIncomplete)
        } else if responseStatus.map({ !(200...299).contains($0) }) ?? true {
            message = LocalizedMessage(WebPageAccessError.pageUnavailable)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        report(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        report(error)
    }

    private func report(_ error: any Error) {
        guard (error as NSError).code != NSURLErrorCancelled else { return }
        isLoading = false
        message = LocalizedMessage(error)
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationResponse: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        if navigationResponse.isForMainFrame {
            let response = navigationResponse.response as? HTTPURLResponse
            responseStatus = response?.statusCode
            responseIsChallenge = response?.value(forHTTPHeaderField: "cf-mitigated")?
                .trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "challenge"
            currentURL = navigationResponse.response.url
            if let url = currentURL, WebPageAccess.sameWebsite(requestedURL, url),
               isSourceNavigation || WebPageAccess.samePage(requestedURL, url)
                    || WebPageAccess.samePage(resolvedSourceURL, url) {
                // 接受源页面的正常服务端重定向，但不把用户点开的其他文章纳入源页面。
                resolvedSourceURL = url
                isSourceNavigation = true
            }
        }
        return .allow
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        if navigationAction.targetFrame?.isMainFrame != false {
            guard let url = navigationAction.request.url, WebPageAccess.isWebURL(url) else {
                return .cancel
            }
            let matchesSource = WebPageAccess.samePage(requestedURL, url)
                || WebPageAccess.samePage(resolvedSourceURL, url)
            if matchesSource {
                isSourceNavigation = true
            } else if navigationAction.navigationType != .other || !isLoading {
                isSourceNavigation = false
            }
            if navigationAction.targetFrame == nil {
                let request = navigationAction.request
                DispatchQueue.main.async { [weak webView] in webView?.load(request) }
                return .cancel
            }
        }
        return .allow
    }

    private struct PagePayload: Decodable {
        let url: String
        let title: String
        let content: String
        let metadataHTML: String
        let challengeMarker: Bool
    }

    private static let captureScript = #"""
    (() => {
        const fields = new Set(['og:title', 'og:description', 'og:image', 'og:site_name', 'og:url',
            'twitter:title', 'twitter:description', 'twitter:image', 'description']);
        let head = '';
        let inspected = 0;
        for (const node of document.head?.querySelectorAll('title, meta[name], meta[property], link[rel]') || []) {
            if (++inspected > 1024) break;
            const tag = node.tagName.toLowerCase();
            const clean = document.createElement(tag);
            if (tag === 'title') {
                clean.textContent = node.textContent.slice(0, 512);
            } else if (tag === 'meta') {
                const key = (node.getAttribute('property') || node.getAttribute('name') || '').toLowerCase();
                if (!fields.has(key)) continue;
                for (const name of ['property', 'name', 'content']) {
                    if (node.hasAttribute(name)) clean.setAttribute(name, node.getAttribute(name));
                }
            } else {
                const rel = (node.getAttribute('rel') || '').toLowerCase();
                if (!rel.split(/\s+/).includes('icon') && rel !== 'apple-touch-icon') continue;
                clean.setAttribute('rel', rel);
                clean.setAttribute('href', node.getAttribute('href') || '');
            }
            const serialized = clean.outerHTML;
            if (head.length + serialized.length + 1 > 65536) break;
            head += serialized + '\n';
        }
        let content = '';
        if (document.body) {
            const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
            let count = 0;
            while (content.length < 4000 && ++count <= 10000 && walker.nextNode()) {
                const parent = walker.currentNode.parentElement;
                if (!parent || parent.closest('script, style, noscript, form, input, textarea, select, button, [contenteditable], [hidden]')) continue;
                const style = getComputedStyle(parent);
                if (style.display === 'none' || style.visibility === 'hidden' || !parent.getClientRects().length) continue;
                content += walker.currentNode.textContent.trim() + ' ';
            }
        }
        const challengeMarker = Array.from(document.scripts).slice(0, 256).some(script =>
            script.src.includes('/cdn-cgi/challenge-platform/') ||
            script.textContent.slice(0, 16384).includes('window._cf_chl_opt'));
        return JSON.stringify({
            url: location.href,
            title: (document.title || '').slice(0, 512),
            content: content.trim().slice(0, 4000),
            metadataHTML: '<head>' + head + '</head>',
            challengeMarker
        });
    })()
    """#
}

private struct VerificationWebView: NSViewRepresentable {
    let browser: WebPageVerificationBrowser

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        browser.attach(webView)
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    static func dismantleNSView(_ nsView: WKWebView, coordinator: ()) {
        nsView.stopLoading()
        nsView.navigationDelegate = nil
    }
}
#endif
