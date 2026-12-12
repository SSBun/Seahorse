#if os(macOS)

import SwiftStreamingMarkdown
import SwiftUI

private struct AgentChatMessage: Identifiable, Hashable {
    enum Role {
        case user
        case assistant
        case error
    }

    let id = UUID()
    let role: Role
    let text: String
    let results: [Bookmark]
    var writeOutcomes: [AgentWriteOutcome] = []
    var error: (any Error)? = nil

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

private struct AgentPendingAction {
    let confirmation: AgentConfirmation
    let expectedInTrash: Bool?
}

struct AgentPanelView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @Environment(ItemDetailState.self) private var itemDetailState
    @Environment(\.locale) private var locale
    @ObservedObject private var settings = AISettings.shared
    @State private var isInputFocused = false

    @State private var messages: [AgentChatMessage] = []
    @State private var inputText = ""
    @State private var isWorking = false
    @State private var pendingAction: AgentPendingAction?
    @State private var sessionID = UUID()

    private let agentService: AgentService
    private let contentWidth: CGFloat = 760
    private let bottomAnchor = "conversation-bottom"

    init(agentService: AgentService = AgentService()) {
        self.agentService = agentService
    }

    var body: some View {
        VStack(spacing: 0) {
            if messages.isEmpty {
                welcome
            } else {
                transcript
            }
            composer
        }
        .frame(minWidth: 360, idealWidth: 520, maxWidth: .infinity,
               minHeight: 460, idealHeight: 720, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: newConversation) {
                    Label("New Conversation", systemImage: "square.and.pencil")
                }
                .help("Start a new conversation")
                .disabled(messages.isEmpty || isWorking || pendingAction != nil)
            }
        }
        .onAppear { isInputFocused = true }
    }

    private var welcome: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 64, height: 64)
                        .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 18))

                    Text("Manage your collection with Agent")
                        .font(.title2.weight(.semibold))
                    Text("Find bookmarks, edit saved links, or organize tags.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 8) {
                    suggestion("Find articles about Swift", icon: "chevron.left.forwardslash.chevron.right")
                    suggestion("What did I save recently?", icon: "clock")
                    suggestion("Suggest tags to merge", icon: "tag")
                }
                .frame(maxWidth: 360)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.vertical, 36)
            .frame(minHeight: 320)
        }
        .defaultScrollAnchor(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func suggestion(_ text: String, icon: String) -> some View {
        Button {
            inputText = Localization.string(text)
            isInputFocused = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .frame(width: 18)
                    .foregroundStyle(.secondary)
                Text(LocalizedStringKey(text))
                    .font(.callout)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.left")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(.separator.opacity(0.5))
        }
    }

    private var transcript: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    ForEach(messages) { message in
                        AgentChatMessageView(message: message, openBookmark: openBookmark)
                            .id(message.id)
                    }
                    if let pendingAction {
                        confirmationCard(pendingAction)
                    }
                    if isWorking {
                        HStack(spacing: 10) {
                            ProgressView().controlSize(.small)
                            Text("Working on your request…")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                        .accessibilityElement(children: .combine)
                    }
                    Color.clear.frame(height: 1).id(bottomAnchor)
                }
                .padding(20)
                .frame(maxWidth: contentWidth)
                .frame(maxWidth: .infinity)
            }
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentSize.height
            } action: { _, _ in
                proxy.scrollTo(bottomAnchor, anchor: .bottom)
            }
        }
    }

    private var composer: some View {
        VStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 12) {
                AgentChatInput(text: $inputText, isFocused: $isInputFocused, onSend: send)
                    .frame(height: 68)
                    .overlay(alignment: .topLeading) {
                        if inputText.isEmpty {
                            Text("Ask Agent to find or organize something…")
                                .foregroundStyle(.tertiary)
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel("Message")

                HStack(alignment: .center, spacing: 12) {
                    Label {
                        Text(providerDescription)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    } icon: {
                        Image(systemName: "sparkles")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .help(providerDescription)

                    Spacer(minLength: 0)

                    Button(action: send) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(width: 20, height: 20)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isWorking || pendingAction != nil)
                    .accessibilityLabel("Send message")
                    .help("Send message (⌘Return)")
                }
            }
            .padding(14)
            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(isInputFocused ? Color.accentColor.opacity(0.65) : Color(nsColor: .separatorColor), lineWidth: 1)
            }

            Text("⌘Return to send")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .frame(maxWidth: contentWidth)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    private var providerDescription: String {
        guard let provider = settings.selectedAgentProvider else {
            return Localization.string("Select a provider in Settings", locale: locale)
        }
        return "\(provider.name) · \(provider.model)"
    }

    private func openBookmark(_ bookmark: Bookmark) {
        itemDetailState.showItem(bookmark.id, source: "agent")
    }

    private func newConversation() {
        guard !isWorking, pendingAction == nil else { return }
        messages = []
        inputText = ""
        sessionID = UUID()
        isInputFocused = true
    }

    private func send() {
        let message = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty, !isWorking, pendingAction == nil else { return }

        inputText = ""
        messages.append(AgentChatMessage(role: .user, text: message, results: []))
        submit { try await agentService.send(message, to: sessionID) }
    }

    private func decide(_ action: AgentPendingAction, approved: Bool) {
        guard pendingAction?.confirmation.id == action.confirmation.id, !isWorking else { return }
        pendingAction = nil
        submit {
            try await agentService.confirm(
                action.confirmation,
                approved: approved,
                expectedInTrash: action.expectedInTrash,
                in: sessionID
            )
        }
    }

    private func submit(_ request: @escaping @MainActor () async throws -> AgentSearchResponse) {
        isWorking = true
        Task { @MainActor in
            defer { isWorking = false }
            do {
                let response = try await request()
                let results = response.bookmarkIDs.compactMap { dataStorage.item(for: $0)?.asBookmark }
                let outcomes = response.writeOutcomes ?? []
                if !response.answer.isEmpty || !results.isEmpty || !outcomes.isEmpty {
                    messages.append(AgentChatMessage(
                        role: .assistant, text: response.answer, results: results, writeOutcomes: outcomes
                    ))
                }
                pendingAction = response.confirmation.map { confirmation in
                    let itemID = confirmation.arguments["id"]?.stringValue.flatMap(UUID.init(uuidString:))
                    let inTrash = itemID.flatMap { dataStorage.itemIncludingDeleted(for: $0)?.isDeleted }
                    return AgentPendingAction(
                        confirmation: confirmation,
                        expectedInTrash: confirmation.tool == "delete_item" ? inTrash : nil
                    )
                }
            } catch {
                messages.append(AgentChatMessage(role: .error, text: "", results: [], error: error))
            }
        }
    }

    private func confirmationCard(_ action: AgentPendingAction) -> some View {
        let confirmation = action.confirmation
        let deletesItem = confirmation.tool == "delete_item"
        return VStack(alignment: .leading, spacing: 12) {
            Label(actionHeading(action), systemImage: "checkmark.circle")
                .font(.headline)
            ForEach(confirmation.arguments.keys.sorted(), id: \.self) { key in
                if let value = confirmation.arguments[key] {
                    LabeledContent(argumentLabel(key)) {
                        Text(argumentValue(value, for: key, tool: confirmation.tool))
                            .multilineTextAlignment(.trailing)
                            .textSelection(.enabled)
                    }
                }
            }
            HStack {
                Spacer()
                Button("Skip") { decide(action, approved: false) }
                Button(action.expectedInTrash == true && deletesItem ? "Delete Permanently" : "Apply") {
                    decide(action, approved: true)
                }
                .buttonStyle(.borderedProminent)
                .disabled(deletesItem && action.expectedInTrash == nil)
            }
        }
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
    }

    private func actionHeading(_ action: AgentPendingAction) -> LocalizedStringKey {
        guard action.confirmation.tool == "delete_item" else { return toolTitle(action.confirmation.tool) }
        switch action.expectedInTrash {
        case true?: return "Permanently Delete Item"
        case false?: return "Move Item to Trash"
        case nil: return "Item No Longer Available"
        }
    }

    private func argumentLabel(_ key: String) -> LocalizedStringKey {
        switch key {
        case "id": "Item"
        case "sourceId": "Tag to remove"
        case "targetId": "Tag to keep"
        case "title": "Title"
        case "url": "URL"
        case "notes": "Notes"
        case "tagIds": "Tags"
        case "categoryId": "Category"
        case "isFavorite": "Favorite"
        case "posterImageURL": "Poster image URL"
        case "posterImagePath": "Poster image path"
        default: LocalizedStringKey(key)
        }
    }

    private func argumentValue(_ value: JSONValue, for key: String, tool: String) -> String {
        if let id = value.stringValue.flatMap(UUID.init(uuidString:)) {
            switch key {
            case "sourceId", "targetId":
                return dataStorage.tag(for: id)?.name ?? id.uuidString
            case "id" where tool == "delete_tag":
                return dataStorage.tag(for: id)?.name ?? id.uuidString
            case "categoryId":
                return dataStorage.category(for: id)?.name ?? id.uuidString
            case "id":
                let item = dataStorage.itemIncludingDeleted(for: id)
                return item?.asBookmark?.title
                    ?? item?.asImageItem?.imagePath
                    ?? item?.asTextItem?.contentPreview
                    ?? id.uuidString
            default:
                break
            }
        }
        if key == "tagIds", let ids = value.stringArrayValue {
            if ids.isEmpty { return Localization.string("None", locale: locale) }
            return ids.map { id in
                UUID(uuidString: id).flatMap { dataStorage.tag(for: $0)?.name } ?? id
            }.formatted(.list(type: .and).locale(locale))
        }
        if let string = value.stringValue, !string.isEmpty { return string }
        if let bool = value.boolValue { return Localization.string(bool ? "Yes" : "No", locale: locale) }
        switch value {
        case .string(""), .null:
            return Localization.string("Clear value", locale: locale)
        default:
            return (try? JSONEncoder().encode(value)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
        }
    }
}

private func toolTitle(_ tool: String) -> LocalizedStringKey {
    switch tool {
    case "create_bookmark": "Create Bookmark"
    case "update_bookmark": "Edit Bookmark"
    case "delete_item": "Delete Item"
    case "delete_tag": "Delete Tag"
    case "merge_tags": "Merge Tags"
    default: LocalizedStringKey(tool)
    }
}

private struct AgentChatMessageView: View {
    @Environment(\.locale) private var locale
    let message: AgentChatMessage
    let openBookmark: (Bookmark) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if message.role == .user {
                HStack {
                    Spacer(minLength: 44)
                    Text(message.text)
                        .textSelection(.enabled)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: message.role == .error ? "exclamationmark.circle" : "sparkles")
                        .foregroundStyle(message.role == .error ? Color.orange : Color.accentColor)
                    Text(LocalizedStringKey(message.role == .error ? "Couldn’t complete the request" : "Seahorse"))
                        .font(.callout.weight(.semibold))
                    Spacer(minLength: 0)
                    if !displayText.isEmpty {
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(displayText, forType: .string)
                        } label: {
                            Image(systemName: "doc.on.doc")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.secondary)
                        .help("Copy response")
                        .accessibilityLabel("Copy response")
                    }
                }
                ForEach(Array(message.writeOutcomes.enumerated()), id: \.offset) { _, outcome in
                    writeOutcomeRow(outcome)
                }
                if !displayText.isEmpty {
                    Group {
                        if message.role == .error {
                            Text(verbatim: displayText)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            MarkdownView(text: displayText, config: MarkdownRenderConfig(blockSpacing: 12))
                        }
                    }
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            if !message.results.isEmpty {
                Text("\(message.results.count) bookmarks")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                VStack(spacing: 8) {
                    ForEach(message.results) { bookmark in
                        resultButton(bookmark)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(message.role == .error ? 14 : 0)
        .background {
            if message.role == .error {
                RoundedRectangle(cornerRadius: 12).fill(Color.orange.opacity(0.08))
            }
        }
    }

    private var displayText: String {
        message.error.map { LocalizedMessage($0).string(locale: locale) } ?? message.text
    }

    private func writeOutcomeRow(_ outcome: AgentWriteOutcome) -> some View {
        let status: LocalizedStringKey = switch outcome.status {
        case .completed: "Completed"
        case .skipped: "Skipped"
        case .failed: "Failed"
        }
        return VStack(alignment: .leading, spacing: 4) {
            LabeledContent(toolTitle(outcome.tool)) { Text(status) }
            if let error = outcome.error {
                Text(verbatim: error)
                    .textSelection(.enabled)
            }
        }
        .font(.callout)
        .foregroundStyle(outcome.status == .failed ? Color.orange : Color.secondary)
    }

    private func resultButton(_ bookmark: Bookmark) -> some View {
        Button {
            openBookmark(bookmark)
        } label: {
            HStack(spacing: 12) {
                BookmarkIconView(iconString: bookmark.icon, size: 18)
                    .frame(width: 34, height: 34)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 3) {
                    Text(bookmark.title)
                        .font(.callout.weight(.medium))
                        .lineLimit(2)
                    Text(bookmark.url)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color(nsColor: .separatorColor).opacity(0.6))
            }
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .help("Open \(bookmark.title) in Seahorse")
    }
}

#endif
