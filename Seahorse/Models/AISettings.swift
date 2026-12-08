//
//  AISettings.swift
//  Seahorse
//
//  Created by caishilin on 2025/11/14.
//

import Foundation
import SwiftUI

@MainActor
class AISettings: ObservableObject {
    static let shared = AISettings()

    private static let agentProvidersKey = "ai_agent_providers"
    private static let selectedAgentProviderIDKey = "ai_selected_agent_provider_id"
    private static let selectedImageProviderIDKey = "ai_selected_image_provider_id"
    private static let codexImageModelKey = "ai_codex_image_model"

    private let agentProviderCredentials = AgentProviderCredentialStore()
    
    @Published var apiBaseURL: String {
        didSet {
            UserDefaults.standard.set(apiBaseURL, forKey: "ai_api_base_url")
        }
    }
    
    @Published var apiToken: String {
        didSet {
            UserDefaults.standard.set(apiToken, forKey: "ai_api_token")
        }
    }
    
    @Published var model: String {
        didSet {
            UserDefaults.standard.set(model, forKey: "ai_model")
        }
    }

    @Published private(set) var agentProviders: [AgentProviderProfile] {
        didSet {
            guard let data = try? JSONEncoder().encode(agentProviders) else { return }
            UserDefaults.standard.set(data, forKey: Self.agentProvidersKey)
        }
    }

    @Published private(set) var selectedAgentProviderID: String {
        didSet {
            UserDefaults.standard.set(selectedAgentProviderID, forKey: Self.selectedAgentProviderIDKey)
        }
    }

    @Published private(set) var selectedImageProviderID: String {
        didSet {
            UserDefaults.standard.set(selectedImageProviderID, forKey: Self.selectedImageProviderIDKey)
        }
    }

    @Published var additionalParsingInstructions: String {
        didSet {
            UserDefaults.standard.set(additionalParsingInstructions, forKey: "ai_additional_parsing_instructions")
        }
    }
    
    @Published var aiLanguage: AILanguage {
        didSet {
            UserDefaults.standard.set(aiLanguage.rawValue, forKey: "ai_language")
        }
    }

    @Published var imageModel: String {
        didSet {
            UserDefaults.standard.set(imageModel, forKey: "ai_image_model")
        }
    }

    @Published var codexImageModel: String {
        didSet {
            UserDefaults.standard.set(codexImageModel, forKey: Self.codexImageModelKey)
        }
    }

    @Published var autoParsingEnabled: Bool {
        didSet {
            UserDefaults.standard.set(autoParsingEnabled, forKey: "ai_auto_parsing_enabled")
        }
    }

    @Published var autoParsingCreateTags: Bool {
        didSet {
            UserDefaults.standard.set(autoParsingCreateTags, forKey: "ai_auto_parsing_create_tags")
        }
    }
    
    private init() {
        // Load from UserDefaults or use defaults
        let apiBaseURL = UserDefaults.standard.string(forKey: "ai_api_base_url") ?? "https://api.openai.com/v1"
        let apiToken = UserDefaults.standard.string(forKey: "ai_api_token") ?? ""
        let model = UserDefaults.standard.string(forKey: "ai_model") ?? "gpt-4o-mini"
        self.apiBaseURL = apiBaseURL
        self.apiToken = apiToken
        self.model = model

        let savedProviders = UserDefaults.standard.data(forKey: Self.agentProvidersKey)
            .flatMap { try? JSONDecoder().decode([AgentProviderProfile].self, from: $0) }
        let previousProvider = UserDefaults.standard.string(forKey: "ai_agent_provider")
        let agentProviders: [AgentProviderProfile]
        if let savedProviders {
            agentProviders = savedProviders
        } else if !apiToken.isEmpty {
            var migratedProviders = AgentProviderProfile.initialProfiles(apiBaseURL: apiBaseURL, model: model)
            if previousProvider == AgentProviderKind.openAICodex.rawValue {
                migratedProviders.insert(.codex, at: 0)
            }
            agentProviders = migratedProviders
        } else if previousProvider == AgentProviderKind.openAICodex.rawValue {
            agentProviders = [.codex]
        } else {
            agentProviders = []
        }

        let migratedSelection = previousProvider == AgentProviderKind.openAICodex.rawValue
            ? AgentProviderProfile.codexID
            : AgentProviderProfile.legacyOpenAIID
        let savedSelection = UserDefaults.standard.string(forKey: Self.selectedAgentProviderIDKey)
        let availableAgents = agentProviders.filter { $0.isEnabled(for: .agent) }
        let preferredAgentID = savedSelection ?? migratedSelection
        let selectedAgentProviderID = preferredAgentID.isEmpty ? "" : (
            availableAgents.first(where: { $0.id == preferredAgentID })?.id
                ?? availableAgents.first?.id ?? ""
        )
        self.agentProviders = agentProviders
        self.selectedAgentProviderID = selectedAgentProviderID

        let savedImageProviderID = UserDefaults.standard.string(forKey: Self.selectedImageProviderIDKey)
        let availableImages = agentProviders.filter { $0.isEnabled(for: .imageGeneration) }
        let defaultImageProviderID = availableImages.first(where: {
            $0.id == AgentProviderProfile.legacyOpenAIID
        })?.id ?? availableImages.first?.id ?? ""
        self.selectedImageProviderID = savedImageProviderID == "" ? "" : (
            availableImages.first(where: { $0.id == savedImageProviderID })?.id
                ?? defaultImageProviderID
        )

        self.imageModel = UserDefaults.standard.string(forKey: "ai_image_model") ?? "gpt-image-2"
        self.codexImageModel = UserDefaults.standard.string(forKey: Self.codexImageModelKey) ?? "gpt-5.4"
        
        self.additionalParsingInstructions = UserDefaults.standard.string(
            forKey: "ai_additional_parsing_instructions"
        ) ?? ""
        
        // Load AI Language or use English as default
        if let savedLanguage = UserDefaults.standard.string(forKey: "ai_language"),
           let language = AILanguage.allCases.first(where: { $0.rawValue == savedLanguage }) {
            self.aiLanguage = language
        } else {
            self.aiLanguage = .english
        }

        self.autoParsingEnabled = UserDefaults.standard.bool(forKey: "ai_auto_parsing_enabled")
        self.autoParsingCreateTags = UserDefaults.standard.object(forKey: "ai_auto_parsing_create_tags") as? Bool ?? true

        if
            savedProviders == nil,
            !apiToken.isEmpty,
            agentProviderCredentials.token(for: AgentProviderProfile.legacyOpenAIID) == nil
        {
            try? agentProviderCredentials.setToken(apiToken, for: AgentProviderProfile.legacyOpenAIID)
        }
        if let data = try? JSONEncoder().encode(agentProviders) {
            UserDefaults.standard.set(data, forKey: Self.agentProvidersKey)
        }
        UserDefaults.standard.set(selectedAgentProviderID, forKey: Self.selectedAgentProviderIDKey)
        UserDefaults.standard.set(selectedImageProviderID, forKey: Self.selectedImageProviderIDKey)
        UserDefaults.standard.removeObject(forKey: "ai_agent_provider")
    }

    /// The profile currently used by the bookmark Agent.
    ///
    /// - Complexity: O(n), where n is the number of saved providers.
    var selectedAgentProvider: AgentProviderProfile? {
        providers(for: .agent).first { $0.id == selectedAgentProviderID }
    }

    var selectedImageProvider: AgentProviderProfile? {
        providers(for: .imageGeneration).first { $0.id == selectedImageProviderID }
    }

    func providers(for purpose: AgentProviderPurpose) -> [AgentProviderProfile] {
        agentProviders.filter { $0.isEnabled(for: purpose) }
    }

    func selectedProviderID(for purpose: AgentProviderPurpose) -> String {
        purpose == .agent ? selectedAgentProviderID : selectedImageProviderID
    }

    func selectProvider(_ providerID: String, for purpose: AgentProviderPurpose) {
        guard providers(for: purpose).contains(where: { $0.id == providerID }) else { return }
        switch purpose {
        case .agent: selectedAgentProviderID = providerID
        case .imageGeneration: selectedImageProviderID = providerID
        }
    }

    func imageModel(for provider: AgentProviderProfile) -> String {
        provider.imageModel ?? (provider.kind == .openAICodex ? codexImageModel : imageModel)
    }

    /// Returns the Keychain token associated with a compatible provider.
    func token(for providerID: String) -> String {
        agentProviderCredentials.token(for: providerID) ?? ""
    }

    /// Saves a connection for one purpose without replacing the other purpose's model or membership.
    func saveProvider(
        _ provider: AgentProviderProfile,
        token: String,
        for purpose: AgentProviderPurpose
    ) throws {
        guard purpose != .imageGeneration || provider.kind.supportsImageGeneration else { return }
        if provider.kind != .openAICodex {
            try agentProviderCredentials.setToken(token, for: provider.id)
        }
        var saved = provider
        if let index = agentProviders.firstIndex(where: { $0.id == provider.id }) {
            let existing = agentProviders[index]
            saved.isEnabledForAgent = existing.isEnabledForAgent
            saved.isEnabledForImageGeneration = existing.isEnabledForImageGeneration
            if purpose == .imageGeneration {
                saved.model = existing.model
            } else {
                saved.imageModel = existing.imageModel
            }
            saved.setEnabled(true, for: purpose)
            agentProviders[index] = saved
        } else {
            saved.isEnabledForAgent = purpose == .agent
            saved.isEnabledForImageGeneration = purpose == .imageGeneration
            agentProviders.append(saved)
        }
        selectProvider(saved.id, for: purpose)
    }

    /// Removes one card, retaining credentials while the other purpose still uses the connection.
    func removeProvider(_ providerID: String, from purpose: AgentProviderPurpose) throws {
        guard let index = agentProviders.firstIndex(where: { $0.id == providerID }) else { return }
        var provider = agentProviders[index]
        provider.setEnabled(false, for: purpose)
        if provider.isEnabled(for: .agent) || provider.isEnabled(for: .imageGeneration) {
            agentProviders[index] = provider
        } else {
            if provider.kind != .openAICodex {
                try agentProviderCredentials.removeToken(for: providerID)
            }
            agentProviders.remove(at: index)
        }
        if selectedAgentProviderID == providerID && !provider.isEnabled(for: .agent) {
            selectedAgentProviderID = providers(for: .agent).first(where: {
                $0.kind != .openAICodex
            })?.id ?? ""
        }
        if selectedImageProviderID == providerID && !provider.isEnabled(for: .imageGeneration) {
            selectedImageProviderID = providers(for: .imageGeneration).first(where: {
                $0.kind != .openAICodex
            })?.id ?? ""
        }
    }

    func selectFallbackProvidersAfterCodexDisconnect() {
        if selectedAgentProviderID == AgentProviderProfile.codexID {
            selectedAgentProviderID = providers(for: .agent).first(where: {
                $0.kind != .openAICodex
            })?.id ?? ""
        }
        if selectedImageProviderID == AgentProviderProfile.codexID {
            selectedImageProviderID = providers(for: .imageGeneration).first(where: {
                $0.kind != .openAICodex
            })?.id ?? ""
        }
    }
}
