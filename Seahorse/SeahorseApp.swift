//
//  SeahorseApp.swift
//  Seahorse
//
//  Created by caishilin on 2025/11/14.
//

import SwiftUI
import OSLog

#if os(macOS)
import AppKit
import Observation

@main
struct SeahorseApp: App {
    // CRITICAL: Initialize StoragePathManager FIRST to establish security-scoped access
    @StateObject private var storagePathManager = StoragePathManager.shared
    @StateObject private var languageManager = LanguageManager.shared
    @StateObject private var dataStorage = DataStorage.shared
    @StateObject private var batchParsingService = BatchParsingService(dataStorage: DataStorage.shared)
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    // Copy monitoring
    @StateObject private var copyMonitor = CopyMonitor.shared

    // Auto AI Parsing
    @StateObject private var autoParsingService = AutoParsingService(dataStorage: DataStorage.shared)

    // Image Generation
    @StateObject private var imageGenerationService = ImageGenerationService.shared

    // Status Bar Manager
    @State private var statusBarManager: StatusBarManager?
    @StateObject private var mcpHelperManager = MCPHelperManager.shared

    // Item Detail Window State - shared across the single window instance
    @State private var itemDetailState = ItemDetailState()

    init() {
        // Ensure storage path manager is initialized before data storage
        // This establishes security-scoped access to custom folders
        _ = StoragePathManager.shared

        // Initialize NotificationService early to set up delegate
        // This ensures notifications show as banners when app is in foreground
        _ = NotificationService.shared

        // Start Sparkle early so scheduled update checks do not depend on opening Settings.
        _ = UpdateManager.shared
    }

    var body: some Scene {
        // Main Window - Single window only (no tabs, no multiple windows)
        Window("Seahorse", id: "main") {
            ContentView(batchParsingService: batchParsingService)
                .environmentObject(dataStorage)
                .environment(itemDetailState)
                .environmentObject(autoParsingService)
                .environmentObject(imageGenerationService)
                .environment(\.locale, languageManager.locale)
                .task {
                    // Start monitoring copy events when app launches
                    copyMonitor.startMonitoring()
                    mcpHelperManager.start()
                }
                .onAppear {
                    DispatchQueue.main.async { itemDetailState.prepareWindow() }
                    if statusBarManager == nil {
                        statusBarManager = StatusBarManager(batchParsingService: batchParsingService)
                    }
                }
        }
        .defaultSize(width: 1200, height: 800)
        .commands {
            // Custom menu commands
            CommandGroup(replacing: .newItem) {}

            // Edit menu with import
            CommandGroup(after: .pasteboard) {
                Button(Localization.string("Import Bookmarks...")) {
                    NotificationCenter.default.post(name: NSNotification.Name("ShowImportDialog"), object: nil)
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])
            }
        }

        Window(Localization.string("Image Generation"), id: "image-generation") {
            ImageGenerationPanelView(service: imageGenerationService)
                .environmentObject(dataStorage)
                .background { LocalizedWindowTitle("Image Generation").frame(width: 0, height: 0) }
                .environment(\.locale, languageManager.locale)
        }
        .defaultSize(width: 760, height: 680)
        .defaultPosition(.center)

        Window(Localization.string("Agent"), id: "agent-chat") {
            AgentPanelView()
                .environmentObject(dataStorage)
                .environment(itemDetailState)
                .background { LocalizedWindowTitle("Agent").frame(width: 0, height: 0) }
                .environment(\.locale, languageManager.locale)
        }
        .defaultSize(width: 520, height: 720)
        .defaultPosition(.center)

        // Settings window
        Settings {
            SettingsView()
                .environmentObject(dataStorage)
                .environment(\.locale, languageManager.locale)
        }
    }
}

// MARK: - Item Detail State

/// Shared state for the single item detail window
/// Ensures only one item detail window can exist and tracks the current item
@MainActor
@Observable
final class ItemDetailState {
    private(set) var currentItemId: UUID?
    private(set) var parsingRequestItemId: UUID?
    @ObservationIgnored private var openRequestStartedAt: TimeInterval?
    @ObservationIgnored private let detailWindow = ItemDetailWindow()

    func prepareWindow() {
        detailWindow.prepare()
    }

    func showItem(
        _ itemId: UUID,
        source: String = "unknown",
        requestedAt: TimeInterval = ProcessInfo.processInfo.systemUptime,
        startsAIParsing: Bool = false,
        onDoubleClick: (() -> Void)? = nil
    ) {
        guard let item = DataStorage.shared.item(for: itemId) else { return }
        openRequestStartedAt = requestedAt
        Log.info("detail_open showItem source=\(source) item_type=\(item.itemType.rawValue) elapsed_ms=\(elapsedSinceOpenRequestMs())", category: .performance)
        if onDoubleClick != nil, let event = NSApp.currentEvent,
           event.type == .leftMouseUp, event.timestamp > 0 {
            let inputDelay = (requestedAt - event.timestamp) * 1000
            Log.info("detail_open mouse_up_to_request elapsed_ms=\(String(format: "%.1f", inputDelay))", category: .performance)
        }
        let parsingItemId = startsAIParsing ? itemId : nil
        if parsingRequestItemId != parsingItemId {
            parsingRequestItemId = parsingItemId
        }
        if currentItemId != itemId {
            currentItemId = itemId
        }
        detailWindow.present(item, state: self, onDoubleClick: onDoubleClick)
    }

    /// Consumes the one-shot AI parsing request for the displayed bookmark.
    func takeAIParsingRequest(for itemId: UUID) -> Bool {
        guard parsingRequestItemId == itemId else { return false }
        parsingRequestItemId = nil
        return true
    }

    func elapsedSinceOpenRequestMs() -> String {
        guard let openRequestStartedAt else { return "n/a" }
        let elapsed = (ProcessInfo.processInfo.systemUptime - openRequestStartedAt) * 1000
        return String(format: "%.1f", elapsed)
    }
}

// App Delegate for handling quit events
@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        Log.info("Syncing data before quit...", category: .general)

        MCPHelperManager.shared.stop()
        DataStorage.shared.forceSaveAllData()

        Log.info("Data sync complete", category: .general)
        return .terminateNow
    }
}

#elseif os(iOS)

@main
struct SeahorseApp: App {
    @StateObject private var languageManager = LanguageManager.shared
    @StateObject private var dataStorage = DataStorage.shared
    @StateObject private var appearanceManager = AppearanceManager.shared
    @StateObject private var autoParsingService = AutoParsingService(dataStorage: DataStorage.shared)

    init() {
        // Initialize NotificationService early to set up delegate
        _ = NotificationService.shared
    }

    var body: some Scene {
        WindowGroup {
            iOSContentView()
                .environmentObject(dataStorage)
                .environmentObject(appearanceManager)
                .environmentObject(autoParsingService)
                .environment(\.locale, languageManager.locale)
        }
    }
}

#endif
