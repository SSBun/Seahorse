#if os(macOS)
import SwiftUI

/// Displays saved connections for either bookmark AI or image generation.
struct AgentProvidersSettingsView: View {
    @StateObject private var settings = AISettings.shared
    @Binding var codexStatus: CodexConnectionStatus
    let purpose: AgentProviderPurpose
    let onEditorDismiss: () -> Void

    @State private var editingProvider: AgentProviderProfile?
    @State private var providerPendingRemoval: AgentProviderProfile?
    @Environment(\.locale) private var locale
    @State private var errorMessage: LocalizedMessage = ""
    @State private var isShowingError = false

    private var providers: [AgentProviderProfile] {
        settings.providers(for: purpose)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(LocalizedStringKey(purpose.title))
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Menu("Add Provider", systemImage: "plus") {
                    ForEach(AgentProviderKind.configurableKinds, id: \.self) { kind in
                        if purpose == .agent || kind.supportsImageGeneration {
                            Button(LocalizedStringKey(kind.displayName)) {
                                editingProvider = kind == .openAICodex
                                    ? settings.agentProviders.first(where: { $0.kind == kind }) ?? .codex
                                    : .make(kind: kind)
                            }
                            .disabled(kind == .openAICodex && providers.contains(where: { $0.kind == kind }))
                        }
                    }
                }
                .fixedSize()
                .accessibilityLabel("Add Provider")
            }

            if providers.isEmpty {
                Text("Add a provider to get started.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
            }

            ForEach(providers) { provider in
                providerCard(provider)
            }

            Text(LocalizedStringKey(purpose == .agent
                 ? "The selected provider powers the bookmark Agent and AI parsing."
                 : "The selected provider generates bookmark cover images."))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .sheet(item: $editingProvider, onDismiss: onEditorDismiss) { provider in
            NavigationStack {
                AgentProviderEditorView(
                    provider: provider,
                    token: settings.token(for: provider.id),
                    purpose: purpose,
                    imageModel: settings.imageModel(for: provider),
                    onConnectionChange: { status in
                        codexStatus = status
                        if status.state == .disconnected {
                            settings.selectFallbackProvidersAfterCodexDisconnect()
                        }
                    },
                    onSave: { profile, token in
                        try settings.saveProvider(profile, token: token, for: purpose)
                    }
                )
            }
            .liveAppLanguage()
        }
        .confirmationDialog(
            "Remove Provider?",
            isPresented: Binding(
                get: { providerPendingRemoval != nil },
                set: { if !$0 { providerPendingRemoval = nil } }
            ),
            presenting: providerPendingRemoval
        ) { provider in
            Button("Remove \(provider.name)", role: .destructive) {
                removeProvider(provider)
            }
        } message: { provider in
            if provider.kind == .openAICodex {
                Text("Remove this provider from \(Localization.string(purpose.title, locale: locale))? Connections used in the other section are kept. This does not sign out of ChatGPT.")
            } else {
                Text("Remove this provider from \(Localization.string(purpose.title, locale: locale))? Connections used in the other section are kept.")
            }
        }
        .alert("Provider", isPresented: $isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            LocalizedMessageText(errorMessage)
        }
    }

    private func providerCard(_ provider: AgentProviderProfile) -> some View {
        let isSelected = settings.selectedProviderID(for: purpose) == provider.id
        let model = purpose == .agent ? provider.model : settings.imageModel(for: provider)
        return HStack(spacing: 12) {
            Button {
                settings.selectProvider(provider.id, for: purpose)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(provider.name)
                            .font(.system(size: 13, weight: .medium))
                        Text("\(Localization.string(provider.kind.displayName, locale: locale)) · \(model)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        if provider.kind == .openAICodex {
                            Text(LocalizedStringKey(codexStatus.state.displayName))
                                .font(.caption)
                                .foregroundStyle(codexStatus.state == .connected ? .green : .secondary)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(provider.kind == .openAICodex && codexStatus.state != .connected)
            .accessibilityLabel("Use \(provider.name) for \(Localization.string(purpose.title, locale: locale))")
            .accessibilityValue(isSelected ? Text("Selected") : Text("Not selected"))
            .accessibilityHint("\(Localization.string(provider.kind.displayName, locale: locale)), \(model)")

            Menu("Provider Actions", systemImage: "ellipsis") {
                Button("Configure", systemImage: "slider.horizontal.3") {
                    editingProvider = provider
                }
                Button("Remove", systemImage: "trash", role: .destructive) {
                    providerPendingRemoval = provider
                }
            }
            .labelStyle(.iconOnly)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("Configure or remove \(provider.name)")
        }
        .padding(12)
        .background(isSelected ? Color.accentColor.opacity(0.08) : Color.primary.opacity(0.025))
        .clipShape(.rect(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(isSelected ? Color.accentColor.opacity(0.45) : Color.primary.opacity(0.1))
        }
    }

    private func removeProvider(_ provider: AgentProviderProfile) {
        do {
            try settings.removeProvider(provider.id, from: purpose)
        } catch {
            errorMessage = LocalizedMessage(error)
            isShowingError = true
        }
        providerPendingRemoval = nil
    }
}
#endif
