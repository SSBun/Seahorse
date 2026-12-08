#if os(macOS)
import SwiftUI

struct OrganizationSettingsView: View {
    @State private var selection = Section.categories
    @State private var showingCategoryEditor = false
    @State private var showingTagEditor = false

    private enum Section: Hashable {
        case categories
        case tags
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Picker("Organization", selection: $selection) {
                    Text(L10n.category).tag(Section.categories)
                    Text(L10n.tag).tag(Section.tags)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 240, alignment: .leading)

                Spacer()

                Button {
                    if selection == .categories {
                        showingCategoryEditor = true
                    } else {
                        showingTagEditor = true
                    }
                } label: {
                    Label("Add", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 16)
            .settingsContentHeight(.organizationHeader)

            ZStack {
                CategoryManagementView(showingEditor: $showingCategoryEditor)
                    .opacity(selection == .categories ? 1 : 0)
                    .allowsHitTesting(selection == .categories)
                    .disabled(selection != .categories)
                    .accessibilityHidden(selection != .categories)
                TagManagementView(showingEditor: $showingTagEditor)
                    .opacity(selection == .tags ? 1 : 0)
                    .allowsHitTesting(selection == .tags)
                    .disabled(selection != .tags)
                    .accessibilityHidden(selection != .tags)
            }
        }
        .preference(key: SettingsOrganizationPageKey.self, value: selection == .categories ? .category : .tag)
    }
}

/// The list takes the available viewport; its item count never determines window height.
struct OrganizationListPanel<Content: View>: View {
    @Binding var search: String
    let count: Int
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search", text: $search)
                    .textFieldStyle(.plain)
                if !search.isEmpty {
                    Button {
                        search = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Search"))
                }
            }
            .padding(10)
            .background(.background, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.background, in: RoundedRectangle(cornerRadius: 8))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.quaternary))

            HStack {
                Text(verbatim: count.formatted())
                    .monospacedDigit()
                Spacer()
                if search.isEmpty {
                    Text("Drag to reorder")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }
}

enum OrganizationEditorMode: String, Identifiable {
    case add, edit
    var id: String { rawValue }
}

struct OrganizationEditorSheet: View {
    let title: Text
    let namePrompt: LocalizedStringKey
    @Binding var name: String
    @Binding var color: Color
    var icon: Binding<String>?
    let isEditing: Bool
    let errorMessage: LocalizedMessage
    let save: () -> Void
    let cancel: () -> Void

    @State private var showingIconPicker = false
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            title
                .font(.headline)

            TextField(namePrompt, text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($nameFocused)
                .onSubmit {
                    if !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { save() }
                }

            if let icon {
                HStack {
                    Text("Icon")
                    Spacer()
                    Button {
                        showingIconPicker = true
                    } label: {
                        Label("Selected Icon", systemImage: icon.wrappedValue)
                    }
                    .sheet(isPresented: $showingIconPicker) {
                        IconPickerSheet(selectedIcon: icon)
                            .liveAppLanguage()
                            .frame(width: 360, height: 480)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Color")
                    .font(.subheadline)
                HStack(spacing: 10) {
                    ForEach(Array(AppConfig.shared.availableColors.enumerated()), id: \.offset) { index, option in
                        Button {
                            color = option
                        } label: {
                            Circle()
                                .fill(option)
                                .frame(width: 24, height: 24)
                                .overlay {
                                    if color == option {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(.white)
                                            .shadow(color: .black.opacity(0.5), radius: 1)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("\(Text("Color")) \(index + 1)"))
                        .accessibilityAddTraits(color == option ? .isSelected : [])
                    }
                }
            }

            if !errorMessage.isEmpty {
                LocalizedMessageText(errorMessage)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Spacer()
                Button("Cancel", action: cancel)
                    .keyboardShortcut(.cancelAction)
                Button(LocalizedStringKey(isEditing ? "Update" : "Add"), action: save)
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(24)
        .frame(width: 420)
        .onAppear { nameFocused = true }
    }
}
#endif
