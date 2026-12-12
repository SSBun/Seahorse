#if os(macOS)

import Foundation

struct AgentSearchResponse: Codable, Equatable, Sendable {
    let answer: String
    let bookmarkIDs: [UUID]
    let confirmation: AgentConfirmation?
    let writeOutcomes: [AgentWriteOutcome]?

    init(
        answer: String,
        bookmarkIDs: [UUID],
        confirmation: AgentConfirmation? = nil,
        writeOutcomes: [AgentWriteOutcome]? = nil
    ) {
        self.answer = answer
        self.bookmarkIDs = bookmarkIDs
        self.confirmation = confirmation
        self.writeOutcomes = writeOutcomes
    }

    private enum CodingKeys: String, CodingKey {
        case answer, confirmation, writeOutcomes
        case bookmarkIDs = "bookmarkIds"
    }
}

struct AgentConfirmation: Codable, Equatable, Sendable {
    let id: String
    let tool: String
    let arguments: [String: JSONValue]
}

struct AgentWriteOutcome: Codable, Equatable, Sendable {
    enum Status: String, Codable, Sendable {
        case completed, skipped, failed
    }

    let tool: String
    let status: Status
    let error: String?
}

struct AgentServiceConfiguration: Sendable {
    let endpoint: URL
    let internalToken: String
    let provider: AgentProviderKind
    let apiToken: String?
    let apiBaseURL: String?
    let model: String

    init(
        endpoint: URL,
        internalToken: String,
        provider: AgentProviderKind = .openAICompatible,
        apiToken: String? = nil,
        apiBaseURL: String? = nil,
        model: String
    ) {
        self.endpoint = endpoint
        self.internalToken = internalToken
        self.provider = provider
        self.apiToken = apiToken
        self.apiBaseURL = apiBaseURL
        self.model = model
    }
}

enum CodexConnectionState: String, Decodable, Sendable {
    case disconnected
    case connecting
    case connected
    case failed

    var displayName: String {
        switch self {
        case .disconnected: "Not connected"
        case .connecting: "Waiting for browser sign-in"
        case .connected: "Connected"
        case .failed: "Connection unavailable"
        }
    }
}

struct CodexConnectionStatus: Decodable, Equatable, Sendable {
    let state: CodexConnectionState
    let error: String?

    private enum CodingKeys: String, CodingKey {
        case state = "status"
        case error
    }
}

/// A model ID and display name returned by a provider's model-list endpoint.
struct ProviderModelDescriptor: Decodable, Equatable, Identifiable, Sendable {
    let id: String
    let name: String
}

/// The operation verified by a lightweight draft-provider request.
struct ProviderTestResult: Decodable, Equatable, Sendable {
    enum Scope: String, Decodable, Sendable {
        /// A text inference request returned an assistant response.
        case inference
        /// The provider confirmed access to the selected image model.
        case modelAccess = "model-access"
    }

    let scope: Scope
}

enum AgentServiceError: LocalizedError {
    case invalidResponse
    case helper(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "The Agent helper returned an invalid response."
        case .helper(let message):
            message
        }
    }
}

actor AgentService {
    typealias ConfigurationProvider = @Sendable () async throws -> AgentServiceConfiguration
    private typealias HelperConfigurationProvider = @Sendable () async throws -> AgentHelperConfiguration

    private let session: URLSession
    private let configurationProvider: ConfigurationProvider
    private let helperConfigurationProvider: HelperConfigurationProvider

    init(session: URLSession = .shared) {
        self.session = session
        configurationProvider = {
            try await AgentService.liveConfiguration()
        }
        helperConfigurationProvider = {
            try await AgentService.liveHelperConfiguration()
        }
    }

    init(session: URLSession, configurationProvider: @escaping ConfigurationProvider) {
        self.session = session
        self.configurationProvider = configurationProvider
        helperConfigurationProvider = {
            let configuration = try await configurationProvider()
            return AgentHelperConfiguration(
                endpoint: configuration.endpoint,
                internalToken: configuration.internalToken
            )
        }
    }

    func send(_ message: String, to sessionID: UUID) async throws -> AgentSearchResponse {
        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMessage.isEmpty else {
            return AgentSearchResponse(answer: "Ask me to find or organize something in your collection.", bookmarkIDs: [])
        }

        let configuration = try await configurationProvider()
        let body = AgentPromptRequest(
            sessionID: sessionID,
            message: trimmedMessage,
            configuration: configuration
        )
        return try await sendAgentRequest(
            body,
            to: configuration.endpoint,
            token: configuration.internalToken
        )
    }

    /// Continues the current Agent turn after the user reviews its pending action.
    func confirm(
        _ confirmation: AgentConfirmation,
        approved: Bool,
        expectedInTrash: Bool?,
        in sessionID: UUID
    ) async throws -> AgentSearchResponse {
        let configuration = try await helperConfigurationProvider()
        let body = AgentDecisionRequest(
            sessionId: sessionID.uuidString,
            confirmationId: confirmation.id,
            approved: approved,
            expectedInTrash: expectedInTrash
        )
        return try await sendAgentRequest(
            body,
            to: configuration.endpoint.appendingPathComponent("confirm"),
            token: configuration.internalToken
        )
    }

    private func sendAgentRequest(
        _ body: some Encodable,
        to endpoint: URL,
        token: String
    ) async throws -> AgentSearchResponse {
        var request = URLRequest(url: endpoint)
        request.timeoutInterval = 330
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AgentServiceError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let error = try? JSONDecoder().decode(AgentErrorResponse.self, from: data)
            throw AgentServiceError.helper(error?.error ?? "Agent helper failed with HTTP \(httpResponse.statusCode).")
        }
        return try JSONDecoder().decode(AgentSearchResponse.self, from: data)
    }

    /// 使用所选 Provider 生成书签解析所需的 JSON 文本。
    func parseBookmark(prompt: String, systemPrompt: String) async throws -> String {
        let configuration = try await configurationProvider()
        var request = URLRequest(
            url: configuration.endpoint.appendingPathComponent("parse")
        )
        request.httpMethod = "POST"
        request.timeoutInterval = 330
        request.setValue("Bearer \(configuration.internalToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(AgentPromptRequest(
            sessionID: UUID(), message: prompt, configuration: configuration,
            systemPrompt: systemPrompt
        ))
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AgentServiceError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let error = try? JSONDecoder().decode(AgentErrorResponse.self, from: data)
            throw AgentServiceError.helper(
                error?.error ?? "Bookmark parsing failed with HTTP \(httpResponse.statusCode)."
            )
        }
        return try JSONDecoder().decode(BookmarkParsingResponse.self, from: data).text
    }

    func codexConnectionStatus() async throws -> CodexConnectionStatus {
        try await codexRequest(method: "GET", response: CodexConnectionStatus.self)
    }

    func startCodexConnection() async throws -> URL {
        let response = try await codexRequest(method: "POST", response: CodexStartResponse.self)
        return response.authorizationURL
    }

    func disconnectCodex() async throws {
        let _: CodexConnectionStatus = try await codexRequest(
            method: "DELETE",
            response: CodexConnectionStatus.self
        )
    }

    /// Tests the supplied draft without saving it or using the selected saved provider.
    func testProvider(
        kind: AgentProviderKind,
        apiBaseURL: String,
        apiToken: String,
        model: String,
        purpose: AgentProviderPurpose
    ) async throws -> ProviderTestResult {
        let model = model.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !model.isEmpty else { throw AgentServiceError.helper("Enter a model name.") }
        let baseURL = apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let token = apiToken.trimmingCharacters(in: .whitespacesAndNewlines)
        if kind != .openAICodex {
            guard let url = URL(string: baseURL), ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
                  url.host != nil else {
                throw AgentServiceError.helper("Enter a valid HTTP or HTTPS API Base URL.")
            }
            guard !token.isEmpty else { throw AgentServiceError.helper("Enter an API key.") }
        }
        let body = try JSONEncoder().encode(ProviderTestRequest(
            configuration: AgentAPIConfiguration(
                provider: kind.rawValue,
                apiToken: kind == .openAICodex ? nil : token,
                apiBaseURL: kind == .openAICodex ? nil : baseURL,
                model: model
            ),
            purpose: purpose.rawValue
        ))
        return try await codexRequest(
            method: "POST",
            path: "agent/providers/test",
            body: body,
            response: ProviderTestResult.self
        )
    }

    /// Queries the draft provider connection without saving it or restricting manual model IDs.
    func providerModels(
        kind: AgentProviderKind,
        apiBaseURL: String,
        apiToken: String
    ) async throws -> [ProviderModelDescriptor] {
        let body = try JSONEncoder().encode(ProviderModelsRequest(
            provider: kind,
            apiBaseURL: kind == .openAICodex ? nil : apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines),
            apiToken: kind == .openAICodex ? nil : apiToken.trimmingCharacters(in: .whitespacesAndNewlines),
            clientVersion: kind == .openAICodex
                ? Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
                : nil
        ))
        return try await codexRequest(
            method: "POST",
            path: "agent/providers/models",
            body: body,
            response: [ProviderModelDescriptor].self
        )
    }

    func generateCodexImage(
        prompt: String,
        model: String,
        referenceImageData: Data? = nil
    ) async throws -> Data {
        let body = try JSONEncoder().encode(CodexImageRequest(
            model: model,
            prompt: prompt,
            referenceImageBase64: referenceImageData?.base64EncodedString()
        ))
        let response = try await codexRequest(
            method: "POST",
            path: "agent/images/codex",
            body: body,
            response: CodexImageResponse.self
        )
        guard
            let data = Data(base64Encoded: response.imageBase64, options: [.ignoreUnknownCharacters]),
            !data.isEmpty
        else {
            throw AgentServiceError.invalidResponse
        }
        return data
    }

    private func codexRequest<Response: Decodable>(
        method: String,
        path: String = "agent/auth/codex",
        body: Data? = nil,
        response: Response.Type
    ) async throws -> Response {
        let configuration = try await helperConfigurationProvider()
        let endpoint = configuration.endpoint
            .deletingLastPathComponent()
            .appendingPathComponent(path)
        var request = URLRequest(url: endpoint)
        if path == "agent/images/codex" {
            request.timeoutInterval = 330
        } else if path == "agent/providers/test" {
            request.timeoutInterval = 40
        }
        request.httpMethod = method
        request.httpBody = body
        request.setValue(
            "Bearer \(configuration.internalToken)",
            forHTTPHeaderField: "Authorization"
        )
        if body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let (data, urlResponse) = try await session.data(for: request)
        guard let httpResponse = urlResponse as? HTTPURLResponse else {
            throw AgentServiceError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let error = try? JSONDecoder().decode(AgentErrorResponse.self, from: data)
            throw AgentServiceError.helper(
                error?.error ?? "Codex connection failed with HTTP \(httpResponse.statusCode)."
            )
        }
        return try JSONDecoder().decode(response, from: data)
    }

    private static func liveConfiguration() async throws -> AgentServiceConfiguration {
        let helper = try await liveHelperConfiguration()
        return try await MainActor.run {
            let aiSettings = AISettings.shared
            guard let provider = aiSettings.selectedAgentProvider else {
                throw AIError.missingProvider
            }
            switch provider.kind {
            case .openAICodex:
                return AgentServiceConfiguration(
                    endpoint: helper.endpoint,
                    internalToken: helper.internalToken,
                    provider: .openAICodex,
                    model: provider.model
                )
            case .openAICompatible, .claudeCompatible:
                break
            }

            let apiToken = aiSettings.token(for: provider.id)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !apiToken.isEmpty else {
                throw AIError.missingAPIKey
            }

            let apiBaseURL = provider.apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !apiBaseURL.isEmpty else {
                throw AIError.missingBaseURL
            }
            guard let baseURL = URL(string: apiBaseURL), baseURL.scheme != nil, baseURL.host != nil else {
                throw AIError.invalidURL(apiBaseURL)
            }

            let model = provider.model.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !model.isEmpty else {
                throw AgentServiceError.helper("AI model is not configured. Please set it in Settings > AI.")
            }
            return AgentServiceConfiguration(
                endpoint: helper.endpoint,
                internalToken: helper.internalToken,
                provider: provider.kind,
                apiToken: apiToken,
                apiBaseURL: baseURL.absoluteString,
                model: model
            )
        }
    }

    private static func liveHelperConfiguration() async throws -> AgentHelperConfiguration {
        return try await MainActor.run {
            MCPHelperManager.shared.start()
            guard let endpoint = URL(
                string: "http://\(MCPSettings.mcpHost):\(MCPSettings.mcpPort)/agent"
            ) else {
                throw AgentServiceError.invalidResponse
            }
            return AgentHelperConfiguration(
                endpoint: endpoint,
                internalToken: MCPSettings.shared.internalToken
            )
        }
    }
}

private struct ProviderTestRequest: Encodable {
    let configuration: AgentAPIConfiguration
    let purpose: String
}

private struct ProviderModelsRequest: Encodable {
    let provider: AgentProviderKind
    let apiBaseURL: String?
    let apiToken: String?
    let clientVersion: String?
}

private struct AgentHelperConfiguration: Sendable {
    let endpoint: URL
    let internalToken: String
}

private struct AgentDecisionRequest: Encodable {
    let sessionId: String
    let confirmationId: String
    let approved: Bool
    let expectedInTrash: Bool?
}

private struct AgentPromptRequest: Encodable {
    let sessionId: String
    let message: String
    let configuration: AgentAPIConfiguration
    let systemPrompt: String?

    init(
        sessionID: UUID,
        message: String,
        configuration: AgentServiceConfiguration,
        systemPrompt: String? = nil
    ) {
        sessionId = sessionID.uuidString
        self.message = message
        self.systemPrompt = systemPrompt
        self.configuration = AgentAPIConfiguration(
            provider: configuration.provider.rawValue,
            apiToken: configuration.apiToken,
            apiBaseURL: configuration.apiBaseURL,
            model: configuration.model
        )
    }
}

private struct BookmarkParsingResponse: Decodable {
    let text: String
}

private struct AgentAPIConfiguration: Encodable {
    let provider: String
    let apiToken: String?
    let apiBaseURL: String?
    let model: String
}

private struct CodexStartResponse: Decodable {
    let authorizationURL: URL
}

private struct CodexImageRequest: Encodable {
    let model: String
    let prompt: String
    let referenceImageBase64: String?
}

private struct CodexImageResponse: Decodable {
    let imageBase64: String
}

private struct AgentErrorResponse: Decodable {
    let error: String
}

#endif
