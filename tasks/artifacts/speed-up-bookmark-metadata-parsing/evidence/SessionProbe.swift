import Foundation
@testable import Seahorse

@main struct SessionProbe {
    @MainActor static func main() async throws {
        let base = URL(string: CommandLine.arguments[1])!
        let page = base.appendingPathComponent("tophub")
        let helper = base.appendingPathComponent("agent")
        let agent = AgentService(session: .shared) {
            AgentServiceConfiguration(endpoint: helper, internalToken: "fixture-only", model: "fixture")
        }
        let ai = AIManager()
        _ = try await ai.fetchWebContent(url: page.absoluteString)
        _ = try await OpenGraphService.shared.fetchMetadata(url: page)
        for number in 0..<10 {
            let variant = number.isMultiple(of: 2) ? "baseline" : "optimized"
            var htmlMS = 0.0
            var metadataMS = 0.0
            var aiMS = 0.0
            let operations = BookmarkParsingOperations(
                fetchWebContent: { url in
                    let start = DispatchTime.now().uptimeNanoseconds
                    let result = try await ai.fetchWebContent(url: url)
                    htmlMS = elapsed(since: start)
                    return result
                },
                fetchMetadata: { url in
                    let start = DispatchTime.now().uptimeNanoseconds
                    let metadata = try await (variant == "baseline" ? loadBefore(url) : OpenGraphService.shared.fetchMetadata(url: url))
                    metadataMS = elapsed(since: start)
                    return metadata
                },
                fetchFavicon: { _ in
                    let icon = base.appendingPathComponent("favicon.ico")
                    let response = try? await URLSession.shared.data(from: icon).1 as? HTTPURLResponse
                    return response?.statusCode == 200 ? icon.absoluteString : nil
                },
                parseContent: { input in
                    let start = DispatchTime.now().uptimeNanoseconds
                    let response = try await agent.parseBookmark(prompt: input.content, systemPrompt: "Local fixture")
                    let parsed = try JSONDecoder().decode(ParsedBookmarkData.self, from: Data(response.utf8))
                    let result = BookmarkParsingPolicy.resolve(parsed, sourceURL: input.url, categories: input.categories, tags: input.tags)
                    aiMS = elapsed(since: start)
                    return result
                }
            )
            let session = BookmarkParsingSession(operations: operations)
            let start = DispatchTime.now().uptimeNanoseconds
            let output = try await session.parse(url: page.absoluteString, categories: [], tags: [])
            let totalMS = elapsed(since: start)
            guard output.metadata?.title == "今日热榜", output.metadata?.imageURL == nil,
                  output.metadata?.faviconURL?.contains("android-icon-192x192.png") == true,
                  output.resolution.refinedTitle == "今日热榜", session.status(for: .readingMetadata).isCompleted else {
                throw CocoaError(.coderInvalidValue)
            }
            let result: [String: Any] = ["variant":variant,"webContentMs":htmlMS,"metadataMs":metadataMS,"simulatedAIMs":aiMS,"totalMs":totalMS]
            print(String(decoding: try JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]), as: UTF8.self))
        }
    }

    static func elapsed(since start: UInt64) -> Double {
        Double(DispatchTime.now().uptimeNanoseconds - start) / 1_000_000
    }

    static func loadBefore(_ url: URL) async throws -> Seahorse.WebMetadata {
        try await BaselineOpenGraphService.shared.fetchMetadata(url: url)
    }
}
