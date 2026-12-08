#if os(macOS)
import SwiftUI

struct TagManagementView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @Binding var showingEditor: Bool

    @State private var editorMode: OrganizationEditorMode?
    @State private var search = ""
    @State private var newTagName = ""
    @State private var selectedColor: Color = AppConfig.shared.defaultTagColor
    @State private var showingAlert = false
    @State private var alertMessage: LocalizedMessage = ""
    @State private var editingTag: Tag?
    @State private var tagToDelete: Tag?
    @State private var showingDeleteConfirmation = false

    private var visibleTags: [Tag] {
        dataStorage.tags.filter { search.isEmpty || $0.name.localizedStandardContains(search) }
    }

    var body: some View {
        OrganizationListPanel(search: $search, count: visibleTags.count) {
            List {
                ForEach(visibleTags) { tag in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(tag.color)
                            .frame(width: 10, height: 10)
                        Text(tag.name)
                            .lineLimit(1)
                            .help(tag.name)
                        Spacer(minLength: 4)
                        Menu {
                            Button("Edit", systemImage: "pencil") { startEditing(tag) }
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                tagToDelete = tag
                                showingDeleteConfirmation = true
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                        }
                        .menuStyle(.borderlessButton)
                        .menuIndicator(.hidden)
                        .fixedSize()
                        .accessibilityLabel(Text("\(tag.name) \(Text("Edit"))"))
                    }
                    .font(.system(size: 13))
                    .padding(.vertical, 7)
                    .listRowSeparator(.visible)
                    .moveDisabled(!search.isEmpty)
                }
                .onMove { source, destination in
                    guard search.isEmpty else { return }
                    dataStorage.reorderTags(fromOffsets: source, toOffset: destination)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {
                if visibleTags.isEmpty {
                    if search.isEmpty {
                        ContentUnavailableView {
                            Label(L10n.tag, systemImage: "tag")
                        } actions: {
                            Button("Add New Tag") { showingEditor = true }
                        }
                    } else {
                        ContentUnavailableView.search(text: search)
                    }
                }
            }
        }
        .preference(key: SettingsContentHeightsKey.self, value: [.tag: 440])
        .onChange(of: showingEditor) { _, isShowing in
            if isShowing {
                resetForm()
                editorMode = .add
            }
        }
        .sheet(item: $editorMode, onDismiss: {
            showingEditor = false
            resetForm()
        }) { mode in
            OrganizationEditorSheet(
                title: mode == .add ? Text("Add New Tag") : Text("\(Text("Edit")) · \(Text(L10n.tag))"),
                namePrompt: "Tag name",
                name: $newTagName,
                color: $selectedColor,
                isEditing: mode == .edit,
                errorMessage: alertMessage,
                save: { mode == .add ? addTag() : updateTag() },
                cancel: { editorMode = nil }
            )
            .liveAppLanguage()
        }
        .alert("Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            LocalizedMessageText(alertMessage)
        }
        .confirmationDialog("Delete Tag", isPresented: $showingDeleteConfirmation, presenting: tagToDelete) { tag in
            Button("Delete", role: .destructive) { deleteTag(tag) }
            Button("Cancel", role: .cancel) { tagToDelete = nil }
        } message: { tag in
            Text("Are you sure you want to delete '\(tag.name)'? This tag will be removed from all bookmarks.")
        }
    }

    private func addTag() {
        let name = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        guard !dataStorage.tagExists(name: name) else {
            alertMessage = "A tag with this name already exists"
            return
        }
        do {
            try dataStorage.addTag(Tag(name: name, color: selectedColor))
            editorMode = nil
        } catch {
            alertMessage = LocalizedMessage(error)
        }
    }

    private func startEditing(_ tag: Tag) {
        editingTag = tag
        newTagName = tag.name
        selectedColor = tag.color
        alertMessage = ""
        editorMode = .edit
    }

    private func updateTag() {
        guard let editing = editingTag else { return }
        let name = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        guard !dataStorage.tagExists(name: name, excluding: editing.id) else {
            alertMessage = "A tag with this name already exists"
            return
        }
        do {
            try dataStorage.updateTag(Tag(id: editing.id, name: name, color: selectedColor))
            editorMode = nil
        } catch {
            alertMessage = LocalizedMessage(error)
        }
    }

    private func deleteTag(_ tag: Tag) {
        do {
            try dataStorage.deleteTag(tag)
        } catch {
            alertMessage = LocalizedMessage(error)
            showingAlert = true
        }
        tagToDelete = nil
    }

    private func resetForm() {
        newTagName = ""
        selectedColor = AppConfig.shared.defaultTagColor
        editingTag = nil
        alertMessage = ""
    }
}

#Preview {
    TagManagementView(showingEditor: .constant(false))
        .environmentObject(DataStorage.shared)
        .frame(width: 600, height: 440)
}
#endif
