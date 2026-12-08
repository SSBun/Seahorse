#if os(macOS)
import SwiftUI

struct CategoryManagementView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @Binding var showingEditor: Bool

    @State private var editorMode: OrganizationEditorMode?
    @State private var search = ""
    @State private var newCategoryName = ""
    @State private var selectedIcon = "folder.fill"
    @State private var selectedColor: Color = AppConfig.shared.defaultCategoryColor
    @State private var showingAlert = false
    @State private var alertMessage: LocalizedMessage = ""
    @State private var editingCategory: Category?
    @State private var categoryToDelete: Category?
    @State private var showingDeleteConfirmation = false

    private let defaultCategoryNames = ["All Bookmarks", "Favorites", "Github", "None"]

    private func isDefaultCategory(_ category: Category) -> Bool {
        defaultCategoryNames.contains(category.name)
    }

    private var visibleCategories: [Category] {
        dataStorage.categories.filter {
            search.isEmpty || $0.name.localizedStandardContains(search)
                || (isDefaultCategory($0) ? Localization.string($0.name == "None" ? "Unclassified" : $0.name) : $0.name)
                    .localizedStandardContains(search)
        }
    }

    var body: some View {
        OrganizationListPanel(search: $search, count: visibleCategories.count) {
            List {
                ForEach(visibleCategories) { category in
                    HStack(spacing: 10) {
                        Image(systemName: category.icon)
                            .foregroundStyle(category.color)
                            .frame(width: 20)
                        category.displayTitle
                            .lineLimit(1)
                            .help(category.name)
                        if isDefaultCategory(category) {
                            Text("(Default)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.quaternary, in: Capsule())
                        }
                        Spacer(minLength: 4)
                        if !isDefaultCategory(category) {
                            Menu {
                                Button("Edit", systemImage: "pencil") { startEditing(category) }
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    categoryToDelete = category
                                    showingDeleteConfirmation = true
                                }
                            } label: {
                                Image(systemName: "ellipsis")
                            }
                            .menuStyle(.borderlessButton)
                            .menuIndicator(.hidden)
                            .fixedSize()
                            .accessibilityLabel(Text("\(category.displayTitle) \(Text("Edit"))"))
                        }
                    }
                    .font(.system(size: 13))
                    .padding(.vertical, 7)
                    .listRowSeparator(.visible)
                    .moveDisabled(!search.isEmpty)
                }
                .onMove { source, destination in
                    guard search.isEmpty else { return }
                    dataStorage.reorderCategories(fromOffsets: source, toOffset: destination)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {
                if visibleCategories.isEmpty {
                    ContentUnavailableView.search(text: search)
                }
            }
        }
        // Request a bounded viewport independently of the number of rows or current window size.
        .preference(key: SettingsContentHeightsKey.self, value: [.category: 440])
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
                title: mode == .add ? Text("Add New Category") : Text("\(Text("Edit")) · \(Text(L10n.category))"),
                namePrompt: "Category name",
                name: $newCategoryName,
                color: $selectedColor,
                icon: $selectedIcon,
                isEditing: mode == .edit,
                errorMessage: alertMessage,
                save: { mode == .add ? addCategory() : updateCategory() },
                cancel: { editorMode = nil }
            )
            .liveAppLanguage()
        }
        .alert("Error", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            LocalizedMessageText(alertMessage)
        }
        .confirmationDialog("Delete Category", isPresented: $showingDeleteConfirmation, presenting: categoryToDelete) { category in
            Button("Delete", role: .destructive) { deleteCategory(category) }
            Button("Cancel", role: .cancel) { categoryToDelete = nil }
        } message: { category in
            Text("Are you sure you want to delete '\(category.name)'? Bookmarks in this category will be moved to the 'None' category.")
        }
    }

    private func addCategory() {
        let name = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        guard !dataStorage.categoryExists(name: name) else {
            alertMessage = "A category with this name already exists"
            return
        }
        do {
            try dataStorage.addCategory(Category(name: name, icon: selectedIcon, color: selectedColor))
            editorMode = nil
        } catch {
            alertMessage = LocalizedMessage(error)
        }
    }

    private func startEditing(_ category: Category) {
        guard !isDefaultCategory(category) else { return }
        editingCategory = category
        newCategoryName = category.name
        selectedIcon = category.icon
        selectedColor = category.color
        alertMessage = ""
        editorMode = .edit
    }

    private func updateCategory() {
        guard let editing = editingCategory else { return }
        let name = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        guard !dataStorage.categoryExists(name: name, excluding: editing.id) else {
            alertMessage = "A category with this name already exists"
            return
        }
        do {
            try dataStorage.updateCategory(Category(id: editing.id, name: name, icon: selectedIcon, color: selectedColor))
            editorMode = nil
        } catch {
            alertMessage = LocalizedMessage(error)
        }
    }

    private func deleteCategory(_ category: Category) {
        guard !isDefaultCategory(category) else { return }
        do {
            try dataStorage.deleteCategory(category)
        } catch {
            alertMessage = LocalizedMessage(error)
            showingAlert = true
        }
        categoryToDelete = nil
    }

    private func resetForm() {
        newCategoryName = ""
        selectedIcon = "folder.fill"
        selectedColor = AppConfig.shared.defaultCategoryColor
        editingCategory = nil
        alertMessage = ""
    }
}

#Preview {
    CategoryManagementView(showingEditor: .constant(false))
        .environmentObject(DataStorage.shared)
        .frame(width: 600, height: 440)
}
#endif
