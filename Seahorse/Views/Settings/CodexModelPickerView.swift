#if os(macOS)
import SwiftUI

/// Searches the Codex models available for the current provider purpose.
struct CodexModelPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    let models: [CodexModelDescriptor]
    let selectedModelID: String
    let onSelect: (CodexModelDescriptor) -> Void

    private var filteredModels: [CodexModelDescriptor] {
        guard !searchText.isEmpty else { return models }
        return models.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.id.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredModels) { model in
                Button {
                    onSelect(model)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(model.name)
                            Text(model.id)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if model.supportsImageGeneration {
                            Image(systemName: "photo")
                                .foregroundStyle(.secondary)
                                .help("Supports image generation")
                        }
                        if model.id == selectedModelID {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .searchable(text: $searchText, prompt: "Search Codex models")
            .navigationTitle("Choose Model")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
        }
        .frame(width: 460, height: 420)
    }
}
#endif
