#if os(macOS)
import SwiftUI

/// Keeps provider edits local until Save; explicit ChatGPT connection actions use the shared account.
struct AgentProviderEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var provider: AgentProviderProfile
    @State private var token: String
    @Environment(\.locale) private var locale
    @State private var errorMessage: LocalizedMessage = ""
    @State private var codexStatus = CodexConnectionStatus(state: .disconnected, error: nil)
    @State private var providerModels: [ProviderModelDescriptor] = []
    @State private var isLoadingModels = false
    @State private var modelListMessage: LocalizedMessage = ""
    @State private var isConnecting = false
    @State private var isShowingModels = false
    @State private var connectionTask: Task<Void, Never>?
    @State private var providerTestRequestID: UUID?
    @State private var providerTestMessage: LocalizedMessage = ""
    @State private var providerTestSucceeded = false

    private let purpose: AgentProviderPurpose
    private let onConnectionChange: (CodexConnectionStatus) -> Void
    private let onSave: (AgentProviderProfile, String) throws -> Void

    init(
        provider: AgentProviderProfile,
        token: String,
        purpose: AgentProviderPurpose,
        imageModel: String,
        onConnectionChange: @escaping (CodexConnectionStatus) -> Void,
        onSave: @escaping (AgentProviderProfile, String) throws -> Void
    ) {
        var draft = provider
        if purpose == .imageGeneration { draft.imageModel = imageModel }
        _provider = State(initialValue: draft)
        _token = State(initialValue: token)
        self.purpose = purpose
        self.onConnectionChange = onConnectionChange
        self.onSave = onSave
    }

    private var selectedModel: Binding<String> {
        Binding(
            get: { purpose == .agent ? provider.model : provider.imageModel ?? "" },
            set: {
                if purpose == .agent { provider.model = $0 } else { provider.imageModel = $0 }
            }
        )
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Type") { Text(LocalizedStringKey(provider.kind.displayName)) }
                TextField("Name", text: $provider.name)
                if provider.kind == .openAICodex {
                    codexConfiguration
                } else {
                    TextField("API Base URL", text: $provider.apiBaseURL)
                    SecureField("API Key", text: $token)
                }
                LabeledContent {
                    HStack(spacing: 8) {
                        TextField("", text: selectedModel)
                            .labelsHidden()
                            .multilineTextAlignment(.trailing)
                            .accessibilityLabel(LocalizedStringKey(purpose == .agent ? "Model" : "Image Model"))
                        Button("Model List") { isLoadingModels = true }
                            .fixedSize()
                            .disabled(isLoadingModels || isConnecting
                                      || (provider.kind == .openAICodex && codexStatus.state != .connected))
                        if isLoadingModels {
                            ProgressView().controlSize(.small)
                        }
                    }
                } label: {
                    Text(LocalizedStringKey(purpose == .agent ? "Model" : "Image Model"))
                }
                Text("Choose a model from the provider or enter a model ID manually.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !modelListMessage.isEmpty {
                    LocalizedMessageText(modelListMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            } footer: {
                Text(LocalizedStringKey(purpose == .agent
                     ? "This model is used for the bookmark Agent and AI parsing."
                     : "This model is used for generating bookmark cover images."))
            }

            if provider.kind == .openAICodex {
                Section {
                    Text("The ChatGPT connection is shared by AI and image generation. Connecting or disconnecting takes effect immediately; model changes are applied when you save.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else if provider.isEnabledForAgent == nil || provider.isEnabledForImageGeneration == nil
                        || (provider.isEnabled(for: .agent) && provider.isEnabled(for: .imageGeneration)) {
                Section {
                    Text("If this connection is used in both sections, its name, address, and API key are shared. Each section keeps its own model.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if !errorMessage.isEmpty {
                LocalizedMessageText(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .textSelection(.enabled)
            }
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            providerActions
        }
        .frame(width: 480, height: 440)
        .navigationTitle(String(
            format: Localization.string("Configure %@", locale: locale),
            Localization.string(provider.kind.displayName, locale: locale)
        ))
        .task {
            guard provider.kind == .openAICodex else { return }
            do {
                let status = try await AgentService().codexConnectionStatus()
                try Task.checkCancellation()
                updateConnection(status)
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = LocalizedMessage(error)
                if codexStatus.state != .connected {
                    updateConnection(CodexConnectionStatus(state: .failed, error: error.localizedDescription))
                }
            }
        }
        .task(id: isLoadingModels) {
            guard isLoadingModels else { return }
            defer { isLoadingModels = false }
            modelListMessage = ""
            let kind = provider.kind
            let baseURL = provider.apiBaseURL
            let apiToken = token
            do {
                let models = try await AgentService().providerModels(
                    kind: kind,
                    apiBaseURL: baseURL,
                    apiToken: apiToken
                )
                try Task.checkCancellation()
                guard provider.kind == kind, provider.apiBaseURL == baseURL, token == apiToken,
                      kind != .openAICodex || codexStatus.state == .connected else { return }
                providerModels = models
                if models.isEmpty {
                    modelListMessage = "No models were returned. Enter a model ID manually."
                } else {
                    isShowingModels = true
                }
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                modelListMessage = "Could not load provider models. You can still enter a model ID manually."
            }
        }
        .task(id: providerTestRequestID) {
            guard let requestID = providerTestRequestID else { return }
            defer {
                if providerTestRequestID == requestID { providerTestRequestID = nil }
            }
            do {
                let result = try await AgentService().testProvider(
                    kind: provider.kind,
                    apiBaseURL: provider.apiBaseURL,
                    apiToken: token,
                    model: selectedModel.wrappedValue,
                    purpose: purpose
                )
                try Task.checkCancellation()
                guard providerTestRequestID == requestID else { return }
                providerTestSucceeded = true
                if result.scope == .modelAccess {
                    providerTestMessage = "Model access verified. Image generation was not tested."
                } else if purpose == .imageGeneration {
                    providerTestMessage = "Text request succeeded. Image generation was not tested."
                } else {
                    providerTestMessage = "Provider test succeeded."
                }
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled, providerTestRequestID == requestID else { return }
                providerTestSucceeded = false
                providerTestMessage = LocalizedMessage(error, prefix: "Provider test failed: %@")
            }
        }
        .onChange(of: provider) { _, _ in resetProviderTest() }
        .onChange(of: token) { _, _ in resetProviderTest() }
        .sheet(isPresented: $isShowingModels) {
            ProviderModelPickerView(
                models: providerModels,
                selectedModelID: selectedModel.wrappedValue,
                onSelect: { model in
                    selectedModel.wrappedValue = model.id
                    isShowingModels = false
                }
            )
            .liveAppLanguage()
        }
        .onDisappear { connectionTask?.cancel() }
    }

    private var providerActions: some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider()
            VStack(alignment: .leading, spacing: 10) {
                if providerTestRequestID != nil {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("Testing provider…")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if !providerTestMessage.isEmpty {
                    LocalizedMessageText(providerTestMessage)
                        .font(.caption)
                        .foregroundStyle(providerTestSucceeded ? Color.green : Color.red)
                        .textSelection(.enabled)
                }
                HStack(spacing: 12) {
                    Button("Test Provider") {
                        providerTestMessage = ""
                        providerTestRequestID = UUID()
                    }
                    .buttonStyle(.bordered)
                    .disabled(providerTestRequestID != nil || isConnecting
                              || (provider.kind == .openAICodex && codexStatus.state != .connected))
                    Spacer(minLength: 12)
                    Button("Cancel", action: dismiss.callAsFunction)
                        .buttonStyle(.bordered)
                        .keyboardShortcut(.cancelAction)
                    Button("Save", action: save)
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.defaultAction)
                        .disabled(isConnecting || (provider.kind == .openAICodex && codexStatus.state != .connected))
                }
                .controlSize(.regular)
            }
            .padding(16)
        }
        .background(.bar)
    }

    private func resetProviderTest() {
        providerTestRequestID = nil
        providerTestMessage = ""
        providerTestSucceeded = false
    }

    private var codexConfiguration: some View {
        Group {
            HStack {
                Text("Connection")
                Spacer()
                HStack {
                    if isConnecting {
                        ProgressView().controlSize(.small)
                    }
                    Text(LocalizedStringKey(codexStatus.state.displayName))
                        .foregroundStyle(codexStatus.state == .connected ? Color.green : .secondary)
                    Button(LocalizedStringKey(codexStatus.state == .connected ? "Disconnect" : "Connect")) {
                        changeConnection()
                    }
                    .disabled(isConnecting || isLoadingModels || providerTestRequestID != nil)
                    .accessibilityLabel(LocalizedStringKey(codexStatus.state == .connected ? "Disconnect ChatGPT" : "Connect ChatGPT"))
                }
            }
        }
    }

    private func updateConnection(_ status: CodexConnectionStatus) {
        if status.state != codexStatus.state { resetProviderTest() }
        codexStatus = status
        onConnectionChange(status)
    }

    private func changeConnection() {
        connectionTask?.cancel()
        errorMessage = ""
        isConnecting = true
        let isDisconnecting = codexStatus.state == .connected
        connectionTask = Task {
            defer { isConnecting = false }
            do {
                let service = AgentService()
                if isDisconnecting {
                    try await service.disconnectCodex()
                    updateConnection(CodexConnectionStatus(state: .disconnected, error: nil))
                    return
                }
                let authorizationURL = try await service.startCodexConnection()
                try Task.checkCancellation()
                guard NSWorkspace.shared.open(authorizationURL) else {
                    throw AgentServiceError.helper("Could not open the ChatGPT sign-in page.")
                }
                updateConnection(CodexConnectionStatus(state: .connecting, error: nil))
                for _ in 0..<600 {
                    try await Task.sleep(for: .milliseconds(500))
                    let status = try await service.codexConnectionStatus()
                    try Task.checkCancellation()
                    updateConnection(status)
                    switch status.state {
                    case .connected:
                        return
                    case .failed:
                        throw AgentServiceError.helper(status.error ?? "ChatGPT sign-in failed.")
                    case .connecting, .disconnected:
                        continue
                    }
                }
                throw AgentServiceError.helper("ChatGPT sign-in timed out. Please try again.")
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = LocalizedMessage(error)
                if codexStatus.state != .connected {
                    updateConnection(CodexConnectionStatus(state: .failed, error: error.localizedDescription))
                }
            }
        }
    }

    private func save() {
        provider.name = provider.name.trimmingCharacters(in: .whitespacesAndNewlines)
        selectedModel.wrappedValue = selectedModel.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !provider.name.isEmpty else {
            errorMessage = "Enter a provider name."
            return
        }
        guard !selectedModel.wrappedValue.isEmpty else {
            errorMessage = "Enter a model name."
            return
        }
        if provider.kind != .openAICodex {
            provider.apiBaseURL = provider.apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            token = token.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let url = URL(string: provider.apiBaseURL),
                  ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
                  url.host != nil else {
                errorMessage = "Enter a valid HTTP or HTTPS API Base URL."
                return
            }
            guard !token.isEmpty else {
                errorMessage = "Enter an API key."
                return
            }
        }
        do {
            try onSave(provider, token)
            dismiss()
        } catch {
            errorMessage = LocalizedMessage(error)
        }
    }
}
#endif
