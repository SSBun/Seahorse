import AppKit
import WebKit
@testable import Seahorse

@main
struct BrowserAccessProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: 760, height: 560),
            styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "Seahorse local webpage diagnostic"
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: window.contentLayoutRect, configuration: configuration)
        window.contentView = webView
        window.orderFront(nil)
        Task {
            let destination = URL(fileURLWithPath: CommandLine.arguments[2])
            do {
                let rows = try await run(webView)
                try JSONSerialization.data(withJSONObject: ["passed": true, "observations": rows], options: [.prettyPrinted, .sortedKeys]).write(to: destination)
            } catch {
                try? JSONSerialization.data(withJSONObject: ["passed": false, "error": String(describing: error)], options: [.prettyPrinted]).write(to: destination)
            }
            webView.stopLoading()
            app.terminate(nil)
        }
        app.run()
    }

    @MainActor static func wait(_ browser: WebPageVerificationBrowser, _ webView: WKWebView, title: String) async throws {
        for _ in 0..<160 {
            if !browser.isLoading && webView.title == title { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw NSError(domain: "Fixture", code: 1, userInfo: [NSLocalizedDescriptionKey: "等待受控网页超时：\(title)，当前\(webView.title ?? "nil")"])
    }

    @MainActor static func recordState(_ browser: WebPageVerificationBrowser, _ webView: WKWebView, _ stage: String) {
        let fields = Mirror(reflecting: browser).children.filter { ["responseStatus", "responseIsChallenge", "navigationGeneration", "isSourceNavigation", "resolvedSourceURL"].contains($0.label ?? "") }
        let responsePolicy = browser.responds(to: NSSelectorFromString("webView:decidePolicyForNavigationResponse:decisionHandler:"))
        let actionPolicy = browser.responds(to: NSSelectorFromString("webView:decidePolicyForNavigationAction:decisionHandler:"))
        let values = fields.map { "\($0.label!)=\(String(describing: $0.value))" }.joined(separator: ", ")
            + ", responseSelector=\(responsePolicy), actionSelector=\(actionPolicy)"
        let path = URL(fileURLWithPath: CommandLine.arguments[2]).appendingPathExtension("states.log")
        let previous = (try? String(contentsOf: path, encoding: .utf8)) ?? ""
        try? (previous + "\(stage): \(values), loading=\(browser.isLoading), title=\(webView.title ?? "nil")\n").write(to: path, atomically: true, encoding: .utf8)
    }

    @MainActor static func run(_ webView: WKWebView) async throws -> [[String: Any]] {
        let base = URL(string: CommandLine.arguments[1])!
        precondition(base.host == "127.0.0.1")
        let source = base.appendingPathComponent("protected")
        let browser = WebPageVerificationBrowser(url: source)
        browser.attach(webView)
        try await wait(browser, webView, title: "Just a moment...")
        recordState(browser, webView, "challenge")
        do { _ = try await browser.capturePage(); preconditionFailure("未完成验证时不应允许读取") }
        catch let error as WebPageAccessError { precondition(error == .pageUnavailable || error == .verificationIncomplete) }
        var rows: [[String: Any]] = [["case": "challenge-before-completion", "rejected": true]]

        // 仅点击本机合成fixture的普通表单按钮；不自动操作真实Cloudflare验证。
        precondition(webView.url?.host == "127.0.0.1")
        try await Task.sleep(for: .seconds(Double.random(in: 2...4)))
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            webView.evaluateJavaScript("document.getElementById('complete').click()") { _, error in
                if let error { continuation.resume(throwing: error) }
                else { continuation.resume() }
            }
        }
        try await wait(browser, webView, title: "Verified fixture article")
        recordState(browser, webView, "after-completion")
        let page = try await browser.capturePage()
        let metadata = try page.metadata()
        precondition(metadata.title == "Verified fixture title" && metadata.description == "Verified fixture description")
        precondition(!page.content.contains("FIXTURE_") && !page.metadataHTML.contains("FIXTURE_"))
        precondition(!page.metadataHTML.contains("csrf-token"))
        rows.append(["case": "after-fixture-completion", "title": page.title, "content": page.content,
                     "metadataTitle": metadata.title ?? "", "image": metadata.imageURL ?? "", "privateFieldsExcluded": true])

        let cancelled = Task { try await browser.capturePage() }
        cancelled.cancel()
        do { _ = try await cancelled.value; preconditionFailure("已取消的读取不应返回页面") }
        catch is CancellationError {}
        rows.append(["case": "cancelled-read", "rejected": true])

        try await Task.sleep(for: .seconds(Double.random(in: 2...4)))
        webView.load(URLRequest(url: base.appendingPathComponent("other")))
        try await wait(browser, webView, title: "Other article")
        do { _ = try await browser.capturePage(); preconditionFailure("站内其他文章不应覆盖书签") }
        catch let error as WebPageAccessError { precondition(error == .sourceChanged) }
        rows.append(["case": "unrelated-page-on-same-site", "rejected": true])

        try await Task.sleep(for: .seconds(Double.random(in: 2...4)))
        let redirected = WebPageVerificationBrowser(url: base.appendingPathComponent("redirect"))
        redirected.attach(webView)
        try await wait(redirected, webView, title: "Verified fixture article")
        let redirectedPage = try await redirected.capturePage()
        try redirectedPage.validate(for: base.appendingPathComponent("redirect"))
        precondition(redirectedPage.url.path == "/protected" && redirectedPage.resolvedSourceURL.path == "/protected")
        rows.append(["case": "source-http-redirect", "accepted": true, "resolvedPath": redirectedPage.url.path])
        try await Task.sleep(for: .seconds(Double.random(in: 2...4)))
        let headerChallenge = WebPageVerificationBrowser(url: base.appendingPathComponent("header-challenge200"))
        headerChallenge.attach(webView)
        try await wait(headerChallenge, webView, title: "Custom verification")
        do { _ = try await headerChallenge.capturePage(); preconditionFailure("200验证头应阻止读取") }
        catch let error as WebPageAccessError { precondition(error == .verificationIncomplete) }
        rows.append(["case": "http200-custom-title-challenge-header", "rejected": true])
        return rows
    }
}
