import AppKit
import SwiftUI
@testable import Seahorse

@main
struct TranslationPreview {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        let window = NSWindow(contentRect: NSRect(x: 80, y: 80, width: 720, height: 650), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.title = "Translation Preview"
        window.contentView = NSHostingView(rootView: TranslationPreviewRoot())
        window.orderFront(nil)
        Task { await runQueueProbe() }
        app.run()
    }

    @MainActor static func runQueueProbe() async {
        var results: [[String: Any]] = []
        let failures: [(String, any Error)] = [
            ("timeout", URLError(.timedOut)), ("tls", URLError(.secureConnectionFailed)),
            ("invalid-response", URLError(.badServerResponse)), ("offline", URLError(.notConnectedToInternet)),
            ("http-403", AIError.webFetchError("HTTP 403: forbidden")),
            ("http-429", AIError.webFetchError("HTTP 429: client error"))
        ]
        for (name, failure) in failures {
            let database = MockDatabase()
            let category = Seahorse.Category(name: "None", icon: "folder", color: .blue)
            try! database.saveCategory(category)
            let bookmark = Bookmark(title: "Unchanged original title", url: "https://example.com/probe", categoryId: category.id, isParsed: true)
            try! database.saveBookmark(bookmark)
            let storage = DataStorage(database: database)
            let service = AutoParsingService(dataStorage: storage, metadataLoader: { _ in throw failure }, observesNotifications: false)
            service.enqueueBookmark(id: bookmark.id)
            for _ in 0..<100 {
                if service.status(for: bookmark.id) == .failed { break }
                try? await Task.sleep(for: .milliseconds(10))
            }
            let saved = storage.item(for: bookmark.id)!.asBookmark!
            let encoded = try! JSONEncoder().encode(saved)
            let decoded = try! JSONDecoder().decode(Bookmark.self, from: encoded)
            let restoredDB = MockDatabase()
            try! restoredDB.saveCategory(category)
            try! restoredDB.saveBookmark(decoded)
            let restoredStorage = DataStorage(database: restoredDB)
            let restored = AutoParsingService(dataStorage: restoredStorage, observesNotifications: false)
            results.append(["case": name, "failed": service.status(for: bookmark.id) == .failed,
                "savedError": saved.enrichmentError ?? "", "originalContentPreserved": saved.title == bookmark.title && saved.url == bookmark.url,
                "codableRoundTrip": decoded.enrichmentError == saved.enrichmentError,
                "restoredMessages": Dictionary(uniqueKeysWithValues: AppLanguage.allCases.map { ($0.code, restored.failureMessage(for: bookmark.id, locale: Locale(identifier: $0.code)) ?? "") })])
        }
        let matrix = URL(fileURLWithPath: CommandLine.arguments[1]).deletingLastPathComponent().appendingPathComponent("queue-error-matrix.json")
        try! JSONSerialization.data(withJSONObject: results, options: [.prettyPrinted, .sortedKeys]).write(to: matrix)
    }
}

struct TranslationPreviewRoot: View {
    @StateObject private var storage: DataStorage
    @StateObject private var parsing: AutoParsingService
    @StateObject private var language = LanguageManager.shared
    @State private var detail = ItemDetailState()
    @State private var showsSettings = false
    @State private var settingsPage = 0
    @State private var showsDiagnostics = false

    init() {
        // 本预览的全部存储均隔离，自动任务和网络请求不启动。
        StoragePathManager.shared.customPath = "/tmp/seahorse-translation-preview-data"
        UserDefaults.standard.set(false, forKey: "autoParsingEnabled")
        let database = MockDatabase()
        let category = Seahorse.Category(name: "None", icon: "folder", color: .blue)
        try! database.saveCategory(category)
        let messages = [
            "Failed to fetch web content: Network error: A TLS error caused the secure connection to fail.",
            "Failed to fetch web content: HTTP 403: forbidden",
            "Failed to fetch web content: HTTP 429: client error",
            "未能完成操作。(NSURLErrorDomain 错误-1011。)",
            "The operation couldn’t be completed. (NSURLErrorDomain error -1011.)",
            ErrorLocalization.canonical(AIError.webFetchError("HTTP 403: forbidden")),
            ErrorLocalization.canonical(AIError.webFetchError("HTTP 429: client error"))
        ]
        for (index, message) in messages.enumerated() {
            try! database.saveBookmark(Bookmark(title: "Original title \(index + 1)", url: "https://example.com/\(index)", categoryId: category.id, isParsed: true, enrichmentStatus: .failed, enrichmentError: message))
        }
        let storage = DataStorage(database: database)
        _storage = StateObject(wrappedValue: storage)
        _parsing = StateObject(wrappedValue: AutoParsingService(dataStorage: storage, observesNotifications: false))
        var matrix: [[String: Any]] = []
        for language in AppLanguage.allCases {
            let locale = Locale(identifier: language.code)
            let outputs = messages.map { ErrorLocalization.message($0, locale: locale) }
            let live = [URLError(.timedOut), URLError(.secureConnectionFailed), URLError(.badServerResponse), URLError(.notConnectedToInternet)]
                .map { LocalizedMessage($0).string(locale: locale) }
            let wrappers = live.map { text in StoredAIError(AIError.webFetchError(text)).message(locale: locale) }
            matrix.append(["language": language.code, "legacyAndCanonical": outputs,
                "directHTTPMessages": ["HTTP 403: forbidden", "HTTP 429: client error"].map { LocalizedMessage(AIError.webFetchError($0)).string(locale: locale) },
                "canonicalHTTPMatchesLegacy": [outputs[1] == outputs[5], outputs[2] == outputs[6]],
                "live": live, "wrapped": wrappers,
                "diagnostics": [401,403,404,410,429,499,503,999].map { code in
                    ErrorLocalization.message(DiagnosticService.status(forHTTPStatusCode: code).reason ?? "", locale: locale)
                },
                "diagnosticDetails": ["The URL format is invalid", "Only HTTP/HTTPS URLs are supported", "Non-HTTP Response", "Secure connection failed"].map { ErrorLocalization.message($0, locale: locale) },
                "unknown": ErrorLocalization.message("Backend supplied detail 123", locale: locale),
                "title": Localization.string("Enrichment Issues", locale: locale)])
        }
        let output = CommandLine.arguments.dropFirst().first ?? "/tmp/seahorse-translation-matrix.json"
        try! JSONSerialization.data(withJSONObject: matrix, options: [.prettyPrinted, .sortedKeys]).write(to: URL(fileURLWithPath: output))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                ForEach(AppLanguage.allCases) { option in
                    Button(option.rawValue) { language.appLanguage = option }
                }
                Button(showsSettings ? "Issues" : "Settings") { showsDiagnostics = false; showsSettings.toggle() }
                Button("Diagnostics") { showsDiagnostics.toggle() }
            }.padding(12)
            if showsDiagnostics {
                VStack {
                    ForEach([401, 403, 404, 410, 429, 503, 999], id: \.self) { code in
                        DiagnosticResultRow(result: BookmarkDiagnosticResult(bookmark: storage.bookmarks[0], status: DiagnosticService.status(forHTTPStatusCode: code), httpStatusCode: code, errorMessage: nil), isSelected: false, onToggle: {})
                    }
                    DiagnosticResultRow(result: BookmarkDiagnosticResult(bookmark: storage.bookmarks[0], status: .unverified(reason: "SSL Error"), httpStatusCode: nil, errorMessage: "Secure connection failed"), isSelected: false, onToggle: {})
                }.environment(\.locale, language.locale)
            } else if showsSettings {
                HStack {
                    ForEach(Array(["Basic", "Organization", "AI", "Advanced", "About"].enumerated()), id: \.offset) { index, name in
                        Button(name) { settingsPage = index }
                    }
                }.padding(8)
                Group {
                    switch settingsPage {
                    case 0: BasicSettingsView()
                    case 1: OrganizationSettingsView()
                    case 2: AISettingsView()
                    case 3: AdvancedSettingsView()
                    default: AboutSettingsView()
                    }
                }
                .environmentObject(storage)
                .environment(\.locale, language.locale)
                .toggleStyle(LeadingSettingsToggleStyle())
                .frame(width: 600, height: 620)
            } else {
                EnrichmentIssuesView(autoParsingService: parsing)
                    .environmentObject(storage)
                    .environment(detail)
                    .environment(\.locale, language.locale)
            }
        }
    }
}
