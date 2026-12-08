import Foundation

/// The independent use of a saved model connection.
enum AgentProviderPurpose: String, CaseIterable, Sendable {
    /// Powers bookmark conversations and parsing.
    case agent
    /// Generates bookmark cover images.
    case imageGeneration

    var title: String {
        switch self {
        case .agent: "AI Providers"
        case .imageGeneration: "Image Generation"
        }
    }
}
