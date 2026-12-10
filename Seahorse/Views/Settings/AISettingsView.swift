#if os(macOS)
//
//  AISettingsView.swift
//  Seahorse
//
//  Created by caishilin on 2025/11/14.
//

import SwiftUI

struct AISettingsView: View {
    @StateObject private var aiSettings = AISettings.shared
    @State private var codexStatus = CodexConnectionStatus(state: .disconnected, error: nil)
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SettingsSection {
                    AgentProvidersSettingsView(
                        codexStatus: $codexStatus,
                        purpose: .agent,
                        onEditorDismiss: providerEditorDidDismiss
                    )
                }

                SettingsSection {
                    AgentProvidersSettingsView(
                        codexStatus: $codexStatus,
                        purpose: .imageGeneration,
                        onEditorDismiss: providerEditorDidDismiss
                    )
                }

                SettingsSection("Parsing") {
                    // Auto AI Parsing
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(isOn: $aiSettings.autoParsingEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Auto AI Parsing")
                                    .font(.system(size: 13, weight: .semibold))
                                Text("Automatically parse new bookmarks with AI to refine title, generate summary, and suggest tags")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)

                        if aiSettings.autoParsingEnabled {
                            Toggle(isOn: $aiSettings.autoParsingCreateTags) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Create New Tags")
                                        .font(.system(size: 12))
                                    Text("Allow AI to create at most two new tags when an existing tag does not fit")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .toggleStyle(.switch)
                            .controlSize(.small)
                        }
                    }

                    Divider()

                    // AI Language Setting
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.aiParsingLanguage)
                            .font(.system(size: 13, weight: .semibold))

                        Picker("", selection: $aiSettings.aiLanguage) {
                            ForEach(AILanguage.allCases) { language in
                                Text(language.rawValue).tag(language)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: 300, alignment: .leading)
                        .accessibilityLabel(L10n.aiParsingLanguage)
                        .accessibilityHint(L10n.aiParsingLanguageHint)

                        Text(L10n.aiParsingLanguageHint)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    Divider()

                    // Additional Parsing Instructions
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Additional Parsing Instructions")
                            .font(.system(size: 13, weight: .semibold))

                        TextEditor(text: $aiSettings.additionalParsingInstructions)
                            .font(.system(size: 12, design: .monospaced))
                            .frame(height: 120)
                            .padding(4)
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(6)

                        Text("Optional preferences for language, tone, or emphasis. Core JSON, category, and tag rules always take priority.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }

                SettingsSection {
                    MCPSettingsSectionView()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(30)
            .settingsContentHeight(.ai)
        }
        .task { await refreshCodexStatus() }
    }

    private func providerEditorDidDismiss() {
        Task { await refreshCodexStatus() }
    }

    private func refreshCodexStatus() async {
        guard aiSettings.agentProviders.contains(where: { $0.kind == .openAICodex }) else { return }
        do {
            let status = try await AgentService().codexConnectionStatus()
            guard !Task.isCancelled else { return }
            codexStatus = status
            if status.state == .disconnected {
                aiSettings.selectFallbackProvidersAfterCodexDisconnect()
            }
        } catch {
            guard !Task.isCancelled else { return }
            codexStatus = CodexConnectionStatus(state: .failed, error: error.localizedDescription)
        }
    }
}

#Preview {
    AISettingsView()
        .frame(width: 600, height: 500)
}


#endif
