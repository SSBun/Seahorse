import SwiftUI
import AppKit

// The production editor and picker are compiled unchanged with these isolated service doubles.
struct ProviderModelDescriptor: Identifiable, Sendable {
    let id: String
    let name: String
}
enum CodexConnectionState: String, Sendable {
    case disconnected, connecting, connected, failed
    var displayName: String { rawValue.capitalized }
}
struct CodexConnectionStatus: Sendable {
    let state: CodexConnectionState
    let error: String?
}
struct ProviderTestResult: Sendable {
    enum Scope: Sendable { case inference, modelAccess }
    let scope: Scope
}
enum AgentServiceError: LocalizedError {
    case helper(String)
    var errorDescription: String? { if case .helper(let value) = self { value } else { nil } }
}
actor AgentService {
    func codexConnectionStatus() -> CodexConnectionStatus { .init(state: .connected, error: nil) }
    func providerModels(kind: AgentProviderKind, apiBaseURL: String, apiToken: String) -> [ProviderModelDescriptor] {
        [.init(id: "gpt-6.2-sol", name: "GPT-6.2-Sol"), .init(id: "gpt-6.3-astra", name: "GPT-6.3-Astra")]
    }
    func disconnectCodex() {}
    func startCodexConnection() -> URL { URL(string: "https://example.invalid")! }
    func testProvider(kind: AgentProviderKind, apiBaseURL: String, apiToken: String, model: String, purpose: AgentProviderPurpose) async throws -> ProviderTestResult {
        try await Task.sleep(for: .seconds(model == "slow" ? 8 : 1))
        if model == "bad" { throw AgentServiceError.helper("Diagnostic provider rejected the model.") }
        return .init(scope: .inference)
    }
}
struct LocalizedMessage: ExpressibleByStringLiteral {
    var text: String
    init(stringLiteral value: String) { text = value }
    init(_ error: any Error, prefix: String? = nil) {
        text = prefix?.replacingOccurrences(of: "%@", with: error.localizedDescription) ?? error.localizedDescription
    }
    var isEmpty: Bool { text.isEmpty }
}
struct LocalizedMessageText: View {
    let message: LocalizedMessage
    init(_ message: LocalizedMessage) { self.message = message }
    var body: some View { Text(message.text) }
}
enum Localization {
    static func string(_ value: String, locale: Locale? = nil) -> String { value }
}
extension View {
    func liveAppLanguage() -> some View { self }
}
struct ProbeRoot: View {
    @State private var showingEditor = true
    var body: some View {
        Button("Open Editor") { showingEditor = true }
            .frame(width: 600, height: 540)
            .sheet(isPresented: $showingEditor) {
                NavigationStack {
                    AgentProviderEditorView(
                        provider: AgentProviderProfile(id: "probe", name: "Codex", kind: .openAICodex, apiBaseURL: "", model: CommandLine.arguments.contains("--failure") ? "bad" : "gpt-6.2-sol"),
                        token: "",
                        purpose: .agent,
                        imageModel: "gpt-6.2-sol",
                        onConnectionChange: { _ in },
                        onSave: { _, _ in }
                    )
                }
            }
    }
}
@main
struct ProviderControlsProbe: App {
    var body: some Scene {
        WindowGroup("Provider Controls Probe") {
            ProbeRoot()
                .preferredColorScheme(.dark)
                .task {
                    try? await Task.sleep(for: .seconds(240))
                    NSApplication.shared.terminate(nil)
                }
        }
    }
}
