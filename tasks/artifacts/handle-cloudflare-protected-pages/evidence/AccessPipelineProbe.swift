import Foundation
@testable import Seahorse

@main
struct AccessPipelineProbe {
    @MainActor static func main() async throws {
        let base = URL(string: CommandLine.arguments[1])!
        let destination = URL(fileURLWithPath: CommandLine.arguments[2])
        var rows: [[String: Any]] = []
        let ai = AIManager()
        let normal = base.appendingPathComponent("normal")
        let direct = try await ai.fetchWebContent(url: normal.absoluteString)
        let metadata = try await OpenGraphService.shared.fetchMetadata(url: normal)
        precondition(direct.title == "Verified fixture article" && metadata.title == "Verified fixture title")
        rows.append(["case": "ordinary-network-path", "title": direct.title, "metadataTitle": metadata.title ?? ""])

        for route in ["protected", "challenge200", "header-challenge200", "forbidden"] {
            for metadataOnly in [false, true] {
                do {
                    let url = base.appendingPathComponent(route)
                    if metadataOnly { _ = try await OpenGraphService.shared.fetchMetadata(url: url) }
                    else { _ = try await ai.fetchWebContent(url: url.absoluteString) }
                    preconditionFailure("受限网页被当作正常结果")
                } catch let error as WebPageAccessError {
                    let expected: WebPageAccessError = route == "forbidden" ? .accessRestricted : .verificationRequired
                    precondition(error == expected)
                    rows.append(["case": route, "metadataOnly": metadataOnly, "error": error.rawValue])
                }
            }
        }
        _ = try await OpenGraphService.shared.fetchMetadata(url: base.appendingPathComponent("turnstile-article"))
        rows.append(["case": "normal-page-with-widget", "allowed": true])

        var fetches = 0
        var metadataFetches = 0
        var faviconFetches = 0
        var modelCalls = 0
        var lastInput = ""
        let operations = BookmarkParsingOperations(
            fetchWebContent: { _ in fetches += 1; throw WebPageAccessError.verificationRequired },
            fetchMetadata: { _ in metadataFetches += 1; throw WebPageAccessError.verificationRequired },
            fetchFavicon: { _ in faviconFetches += 1; return nil },
            parseContent: { input in
                modelCalls += 1
                lastInput = input.content
                return BookmarkParsingResolution(refinedTitle: input.title, summary: "Fixture summary",
                    category: nil, suggestedNewCategoryName: nil, existingTags: [],
                    suggestedNewTagNames: [], suggestedSFSymbol: nil)
            }
        )
        let session = BookmarkParsingSession(operations: operations)
        let source = base.appendingPathComponent("protected")
        do {
            _ = try await session.parse(url: source.absoluteString, categories: [], tags: [])
            preconditionFailure("应要求浏览器验证")
        } catch is WebPageAccessError {}
        precondition(session.requiresBrowserVerification && session.output == nil && modelCalls == 0)
        fetches = 0
        let page = VerifiedWebPage(requestedURL: source, url: source, title: "Verified fixture title",
            content: "Visible article content", metadataHTML: "<head><title>Verified fixture title</title><meta name='description' content='Verified description'><meta property='og:image' content='/poster.png'><link rel='icon' href='/favicon.png'></head>", showsVerification: false)
        let output = try await session.parse(url: source.absoluteString, categories: [], tags: [], verifiedPage: page)
        precondition(fetches == 0 && metadataFetches == 0 && faviconFetches == 0 && modelCalls == 1)
        precondition(output.metadata?.title == page.title && output.metadata?.imageURL == base.appendingPathComponent("poster.png").absoluteString)
        precondition(output.faviconURL == base.appendingPathComponent("favicon.png").absoluteString)
        precondition(!session.requiresBrowserVerification && BookmarkParsingStep.allCases.allSatisfy { session.status(for: $0).isCompleted })
        rows.append(["case": "verified-session", "bodyFetches": fetches, "metadataFetches": metadataFetches,
                     "faviconFetches": faviconFetches, "modelCalls": modelCalls, "input": lastInput])

        let blocked = VerifiedWebPage(requestedURL: source, url: source, title: "Just a moment...",
            content: "Check your browser", metadataHTML: "<head><title>Just a moment...</title></head>", showsVerification: true)
        do { _ = try await session.parse(url: source.absoluteString, categories: [], tags: [], verifiedPage: blocked); preconditionFailure() }
        catch let error as WebPageAccessError { precondition(error == .verificationIncomplete) }
        precondition(session.output == nil && modelCalls == 1)
        do { _ = try await session.parse(url: base.appendingPathComponent("other").absoluteString, categories: [], tags: [], verifiedPage: page); preconditionFailure() }
        catch let error as WebPageAccessError { precondition(error == .sourceChanged) }
        let wrongPage = VerifiedWebPage(requestedURL: source, url: base.appendingPathComponent("other"), title: "Other", content: "Other article", metadataHTML: "<head></head>", showsVerification: false)
        do { try wrongPage.validate(for: source); preconditionFailure() }
        catch let error as WebPageAccessError { precondition(error == .sourceChanged) }
        rows.append(["case": "rejected-incomplete-and-stale-page", "modelCallsUnchanged": modelCalls == 1])

        var bodyRequests = 0
        var secondaryMetadataRequests = 0
        var iconRequests = 0
        var secondaryModels = 0
        var blocksMetadata = false
        let secondary = BookmarkParsingSession(operations: BookmarkParsingOperations(
            fetchWebContent: { url in bodyRequests += 1; return try await ai.fetchWebContent(url: url) },
            fetchMetadata: { url in
                secondaryMetadataRequests += 1
                if blocksMetadata { throw WebPageAccessError.verificationRequired }
                return try await OpenGraphService.shared.fetchMetadata(url: url)
            },
            fetchFavicon: { _ in iconRequests += 1; return nil },
            parseContent: { input in
                secondaryModels += 1
                return BookmarkParsingResolution(refinedTitle: input.title, summary: "Fixture summary",
                    category: nil, suggestedNewCategoryName: nil, existingTags: [], suggestedNewTagNames: [], suggestedSFSymbol: nil)
            }
        ))
        _ = try await secondary.parse(url: normal.absoluteString, categories: [], tags: [])
        precondition(bodyRequests == 1 && secondaryMetadataRequests == 1 && iconRequests == 1 && secondaryModels == 1)
        precondition(!secondary.requiresBrowserVerification)
        blocksMetadata = true
        let missingMetadata = try await secondary.parse(url: normal.absoluteString, categories: [], tags: [])
        precondition(missingMetadata.metadata == nil && secondary.requiresBrowserVerification)
        let normalSnapshot = VerifiedWebPage(requestedURL: normal, url: normal, title: page.title,
            content: page.content, metadataHTML: page.metadataHTML, showsVerification: false)
        _ = try await secondary.parse(url: normal.absoluteString, categories: [], tags: [], verifiedPage: normalSnapshot)
        precondition(bodyRequests == 2 && secondaryMetadataRequests == 2 && iconRequests == 2 && secondaryModels == 3)
        precondition(!secondary.requiresBrowserVerification && secondary.output?.metadata != nil)
        rows.append(["case": "ordinary-session-and-secondary-metadata-recovery", "bodyRequests": bodyRequests,
                     "metadataRequests": secondaryMetadataRequests, "iconRequests": iconRequests, "modelCalls": secondaryModels])

        let cancelledSession = BookmarkParsingSession(operations: BookmarkParsingOperations(
            fetchWebContent: { _ in preconditionFailure() }, fetchMetadata: { _ in preconditionFailure() },
            fetchFavicon: { _ in preconditionFailure() }, parseContent: { _ in throw CancellationError() }
        ))
        do { _ = try await cancelledSession.parse(url: normal.absoluteString, categories: [], tags: [], verifiedPage: normalSnapshot); preconditionFailure() }
        catch is CancellationError {}
        precondition(!cancelledSession.isRunning && cancelledSession.output == nil)
        rows.append(["case": "cancelled-parsing", "noOutput": true])

        let languages = ["en", "zh-Hans", "zh-Hant", "ja", "ko"]
        for error in [WebPageAccessError.verificationRequired, .accessRestricted, .verificationIncomplete, .sourceChanged] {
            let canonical = ErrorLocalization.canonical(error)
            let restored = try JSONDecoder().decode(String.self, from: JSONEncoder().encode(canonical))
            let messages = Dictionary(uniqueKeysWithValues: languages.map { ($0, ErrorLocalization.message(restored, locale: Locale(identifier: $0))) })
            precondition(messages["zh-Hans"] != canonical && messages["ja"] != canonical && messages["ko"] != canonical)
            rows.append(["case": "error-language-roundtrip", "key": canonical, "messages": messages])
        }
        try JSONSerialization.data(withJSONObject: rows, options: [.prettyPrinted, .sortedKeys]).write(to: destination)
        print("网络入口、验证页拒绝、已验证会话零重复抓取、过期输入拒绝及五语错误检查通过")
    }
}
