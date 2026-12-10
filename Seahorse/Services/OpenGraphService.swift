//
//  OpenGraphService.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/03.
//

import Foundation

final class OpenGraphService: Sendable {
    static let shared = OpenGraphService()

    private init() {}

    func fetchMetadata(url: URL) async throws -> WebMetadata {
        DLog("OGP: fetch start url='\(url.absoluteString)'", category: .network)
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        // Use a browser-like User-Agent to avoid being blocked
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await NetworkManager.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            DLog("OGP: bad response", category: .network)
            throw URLError(.badServerResponse)
        }
        try WebPageAccess.check(response: httpResponse, data: data)
        guard (200...299).contains(httpResponse.statusCode) else {
            DLog("OGP: bad response", category: .network)
            throw URLError(.badServerResponse)
        }

        DLog("OGP: response ok status=\(httpResponse.statusCode) bytes=\(data.count)", category: .network)

        guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            DLog("OGP: failed to decode html", category: .network)
            throw URLError(.cannotDecodeContentData)
        }

        let metadata = WebMetadataParser.parse(html, baseURL: url)
        DLog("OGP: parsed title=\(metadata.title ?? "nil") img=\(metadata.imageURL ?? "nil") favicon=\(metadata.faviconURL ?? "nil")", category: .network)
        return metadata
    }
}
