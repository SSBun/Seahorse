#if os(macOS)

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
    var error: (any Error)? = nil

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct AgentPanelView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @Environment(ItemDetailState.self) private var itemDetailState
    @Environment(\.locale) private var locale
    @ObservedObject private var settings = AISettings.shared
    @State private var isInputFocused = false

    @State private var messages: [AgentChatMessage] = []
    @State private var inputText = ""
    @State private var isSearching = false
    @State private var sessionID = UUID()

    private let agentService = AgentService()
    private let contentWidth: CGFloat = 760
    private let bottomAnchor = "conversation-bottom"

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
                .disabled(messages.isEmpty || isSearching)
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

                    Text("Rediscover your bookmarks")
                        .font(.title2.weight(.semibold))
                    Text("Describe what you’re looking for.\nSeahorse will help you find it in your collection.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 8) {
                    suggestion("Find articles about Swift", icon: "chevron.left.forwardslash.chevron.right")
                    suggestion("What did I save recently?", icon: "clock")
                    suggestion("Find design inspiration", icon: "rectangle.3.group")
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
                    if isSearching {
                        HStack(spacing: 10) {
                            ProgressView().controlSize(.small)
                            Text("Searching your bookmarks…")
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
                            Text("Ask about your bookmarks…")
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
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSearching)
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

            Text("Search your collection · ⌘Return to send")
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
        guard !isSearching else { return }
        messages = []
        inputText = ""
        sessionID = UUID()
        isInputFocused = true
    }

    private func send() {
        let query = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty, !isSearching else { return }

        inputText = ""
        messages.append(AgentChatMessage(role: .user, text: query, results: []))
        isSearching = true

        Task { @MainActor in
            do {
                let response = try await agentService.send(query, to: sessionID)
                let bookmarksByID = Dictionary(uniqueKeysWithValues: dataStorage.bookmarks.map { ($0.id, $0) })
                let results = response.bookmarkIDs.compactMap { bookmarksByID[$0] }
                messages.append(AgentChatMessage(role: .assistant, text: response.answer, results: results))
            } catch {
                messages.append(AgentChatMessage(role: .error, text: "", results: [], error: error))
            }
            isSearching = false
        }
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
                Text(renderedText)
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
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

    private var renderedText: AttributedString {
        (try? AttributedString(markdown: displayText, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(displayText)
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
