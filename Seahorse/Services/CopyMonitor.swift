//
//  CopyMonitor.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/03.
//

#if os(macOS)
import SwiftUI
import AppKit
import CoreGraphics
import ApplicationServices
import UniformTypeIdentifiers
import Carbon

@MainActor
class CopyMonitor: ObservableObject {
    static let shared = CopyMonitor(dataStorage: DataStorage.shared)

    // 系统 SDK 将这个常量导入为可变全局变量；使用相同的公开选项键。
    private static let accessibilityPromptKey = "AXTrustedCheckOptionPrompt"
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isMonitoring = false
    private var permissionCheckTimer: Timer?

    // Double-copy detection state
    private var lastCopyTime: Date?
    private var lastCopyContent: ClipboardContent?

    // Configurable properties
    @Published var hasAccessibilityPermission: Bool = false

    @AppStorage("copyMonitorEnabled") var isEnabled: Bool = true {
        didSet {
            if isEnabled {
                startMonitoring()
            } else {
                stopMonitoring()
            }
        }
    }
    
    @AppStorage("copyTimeWindow") var timeWindow: TimeInterval = 5.0 {
        didSet {
            // Clamp between 0.2 and 5 seconds
            let clamped = max(0.2, min(5.0, timeWindow))
            if clamped != timeWindow {
                timeWindow = clamped
            }
        }
    }
    
    @AppStorage("enableCopyFeedback") var enableFeedback: Bool = true
    
    let dataStorage: DataStorage
    private lazy var pasteHandler: PasteHandler = PasteHandler(dataStorage: dataStorage)
    private var hasPromptedForAccessibilityThisSession = false
    
    init(dataStorage: DataStorage) {
        self.dataStorage = dataStorage
        // Initial permission check
        updateAccessibilityPermission()
        // Start periodic permission checking to detect changes
        startPermissionMonitoring()
    }

    // MARK: - Permission Monitoring

    private func startPermissionMonitoring() {
        // Check permission every 2 seconds to detect changes when user returns from System Settings
        // 此 Timer 在主线程 RunLoop 安装，回调同步进入 MainActor。
        permissionCheckTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.updateAccessibilityPermission()
            }
        }
    }

    private func stopPermissionMonitoring() {
        permissionCheckTimer?.invalidate()
        permissionCheckTimer = nil
    }

    private func updateAccessibilityPermission() {
        let hadPermission = hasAccessibilityPermission
        let options = [Self.accessibilityPromptKey: false]
        let hasPermission = AXIsProcessTrustedWithOptions(options as CFDictionary)
        guard hasPermission != hadPermission else { return }
        hasAccessibilityPermission = hasPermission

        // If permission was just granted, try to start monitoring
        if hasPermission && isEnabled {
            Log.info("Accessibility permission granted, starting copy monitoring...", category: .general)
            startMonitoring()
        }
    }

    // MARK: - Monitoring Control
    
    func startMonitoring() {
        guard !isMonitoring && isEnabled else { return }
        
        // Check accessibility permission
        guard checkAccessibilityPermission() else {
            Log.warning("Accessibility permission not granted, requesting...", category: .general)
            // Prompt only once per app session to avoid repeated system dialogs
            if !hasPromptedForAccessibilityThisSession {
                requestAccessibilityPermission()
                hasPromptedForAccessibilityThisSession = true
            }
            // Disable monitoring until user enables permission to avoid loops
            isEnabled = false
            return
        }
        
        // Create event tap
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, userInfo) -> Unmanaged<CGEvent>? in
                guard let userInfo = userInfo else {
                    return Unmanaged.passUnretained(event)
                }
                
                let monitor = Unmanaged<CopyMonitor>.fromOpaque(userInfo).takeUnretainedValue()
                // event tap 的 source 安装在主线程 RunLoop，需要同步返回事件。
                MainActor.assumeIsolated {
                    _ = monitor.handleEvent(proxy: proxy, type: type, event: event)
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        
        guard let eventTap = eventTap else {
            Log.error("Failed to create event tap", category: .general)
            return
        }
        
        // Check if event tap is enabled
        if !CGEvent.tapIsEnabled(tap: eventTap) {
            Log.error("Event tap is not enabled. Please grant accessibility permission.", category: .general)
            return
        }
        
        // Create run loop source
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        guard let runLoopSource = runLoopSource else {
            Log.error("Failed to create run loop source", category: .general)
            return
        }
        
        // Add to run loop
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        isMonitoring = true
        
        Log.info("✅ CopyMonitor started - listening for Cmd+C globally", category: .general)
    }
    
    func stopMonitoring() {
        guard isMonitoring else { return }
        
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            self.runLoopSource = nil
        }
        
        if let eventTap = eventTap {
            CFMachPortInvalidate(eventTap)
            self.eventTap = nil
        }
        
        isMonitoring = false
        Log.info("CopyMonitor stopped", category: .general)
    }
    
    // MARK: - Event Handling
    
    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        // Check if it's a key down event
        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }
        
        // Check for Cmd+C (Command key + 'C' key)
        let flags = event.flags
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        
        // 'C' key code is 8, Command key is .maskCommand
        if flags.contains(.maskCommand) && keyCode == 8 {
            Task { @MainActor in
                await self.handleCopyEvent()
            }
        }
        
        // Pass the event through
        return Unmanaged.passUnretained(event)
    }
    
    private func handleCopyEvent() async {
        // Small delay to ensure clipboard is updated
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Read clipboard content
        guard let content = readClipboardContent() else {
            return
        }
        
        let currentTime = Date()
        
        // Check if this is a double-copy
        if let lastContent = lastCopyContent,
           let lastTime = lastCopyTime,
           content == lastContent,
           currentTime.timeIntervalSince(lastTime) < self.timeWindow {
            // Double copy detected!
            Log.info("🔄 Double copy detected! Saving as collection item...", category: .general)
            await saveAsCollectionItem(content: content)
            
            // Reset state after saving
            lastCopyTime = nil
            lastCopyContent = nil
        } else {
            // Update state
            lastCopyTime = currentTime
            lastCopyContent = content
        }
    }
    
    // MARK: - Clipboard Reading
    
    private func readClipboardContent() -> ClipboardContent? {
        let pasteboard = NSPasteboard.general

        // Finder can provide a file URL alongside the filename as plain text.
        if let fileURLs = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL],
           fileURLs.count == 1,
           let fileURL = fileURLs.first,
           ImageFileService.supportsImageFile(fileURL) {
            return .localImageFile(fileURL)
        }

        // Priority 1: Check for URL
        if let urlString = pasteboard.string(forType: .URL) ?? pasteboard.string(forType: .string),
           let url = URL(string: urlString),
           (url.scheme == "http" || url.scheme == "https" || url.scheme == "file") {
            return .url(urlString)
        }
        
        // Priority 2: Check for plain text
        if let text = pasteboard.string(forType: .string), !text.isEmpty {
            return .text(text)
        }
        
        // Priority 3: Check for image
        if let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)?.first as? NSImage {
            // For images, we'll use a hash or just mark as image
            // Since we can't easily compare images, we'll save it directly
            return .image(image)
        }
        
        return nil
    }
    
    // MARK: - Save Logic
    
    private func saveAsCollectionItem(content: ClipboardContent) async {
        switch content {
        case .localImageFile(let fileURL):
            pasteHandler.createImageItemFromLocalPath(fileURL.path)
        case .url(let urlString):
            await saveURL(urlString)
        case .text(let text):
            await saveText(text)
        case .image(let image):
            await saveImage(image)
        }
    }
    
    private func saveURL(_ urlString: String) async {
        // Use PasteHandler to create bookmark
        await MainActor.run {
            // Create NSItemProvider from URL with proper type registration
            if let url = URL(string: urlString) {
                let provider = NSItemProvider()
                provider.registerObject(url as NSURL, visibility: .all)
                // Register URL type identifier
                provider.registerDataRepresentation(forTypeIdentifier: UTType.url.identifier, visibility: .all) { completion in
                    completion(url.dataRepresentation, nil)
                    return nil
                }
                // Also register as plain text for compatibility
                provider.registerDataRepresentation(forTypeIdentifier: UTType.plainText.identifier, visibility: .all) { completion in
                    completion(urlString.data(using: .utf8), nil)
                    return nil
                }
                pasteHandler.handlePaste(providers: [provider])
            }
        }
    }
    
    private func saveText(_ text: String) async {
        // Check if text already exists (exact match)
        let existingTextItem = dataStorage.activeItems.first { item in
            if let textItem = item.asTextItem {
                return textItem.content == text
            }
            return false
        }
        
        if existingTextItem != nil {
            Log.info("Text already exists, skipping", category: .general)
            return
        }
        
        // Use PasteHandler to create text item
        await MainActor.run {
            let provider = NSItemProvider()
            provider.registerObject(text as NSString, visibility: .all)
            // Register as plain text type identifier
            provider.registerDataRepresentation(forTypeIdentifier: UTType.plainText.identifier, visibility: .all) { completion in
                completion(text.data(using: .utf8), nil)
                return nil
            }
            pasteHandler.handlePaste(providers: [provider])
        }
    }
    
    private func saveImage(_ image: NSImage) async {
        // For images, create a provider that supports image type
        await MainActor.run {
            // Create NSItemProvider that can provide NSImage
            let provider = NSItemProvider()
            
            // Register the image object
            provider.registerObject(image, visibility: .all)
            
            // Also register data representation for better compatibility
            provider.registerDataRepresentation(forTypeIdentifier: UTType.image.identifier, visibility: .all) { completion in
                // Convert NSImage to PNG data
                guard let tiffData = image.tiffRepresentation,
                      let bitmapImage = NSBitmapImageRep(data: tiffData),
                      let pngData = bitmapImage.representation(using: .png, properties: [:]) else {
                    completion(nil, nil)
                    return nil
                }
                completion(pngData, nil)
                return nil
            }
            
            // Use PasteHandler to process
            pasteHandler.handlePaste(providers: [provider])
        }
    }
    
    // MARK: - Permission Management
    
    private func checkAccessibilityPermission() -> Bool {
        let options = [Self.accessibilityPromptKey: false]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    private func requestAccessibilityPermission() {
        let options = [Self.accessibilityPromptKey: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
        // This will show system dialog requesting permission
    }
    
    isolated deinit {
        // Clean up resources synchronously
        permissionCheckTimer?.invalidate()
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
        if let eventTap = eventTap {
            CFMachPortInvalidate(eventTap)
        }
    }
}

// MARK: - Clipboard Content

enum ClipboardContent: Equatable {
    /// A copied local image file identified by its full URL.
    case localImageFile(URL)
    case url(String)
    case text(String)
    case image(NSImage)

    static func == (lhs: ClipboardContent, rhs: ClipboardContent) -> Bool {
        switch (lhs, rhs) {
        case (.localImageFile(let lhsURL), .localImageFile(let rhsURL)):
            return lhsURL == rhsURL
        case (.url(let lhsUrl), .url(let rhsUrl)):
            return lhsUrl.lowercased() == rhsUrl.lowercased()
        case (.text(let lhsText), .text(let rhsText)):
            return lhsText == rhsText
        case (.image, .image):
            // Images are considered equal if both are images
            // For simplicity, we'll just check type
            return true
        default:
            return false
        }
    }
}
#endif
