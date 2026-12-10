//
//  StatusBarManager.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/04.
//

#if os(macOS)
import AppKit
import Combine
import SwiftUI

@MainActor
class StatusBarManager: NSObject {
    private var statusItem: NSStatusItem!
    private var batchParsingService: BatchParsingService
    private var cancellables = Set<AnyCancellable>()
    
    init(batchParsingService: BatchParsingService) {
        self.batchParsingService = batchParsingService
        super.init()
        setupStatusItem()
        setupObservers()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            // Enable layer backing for animations
            button.wantsLayer = true
            
            // Use custom icon, fallback to system symbol if missing
            if let image = NSImage(named: "seahorse_icon") {
                image.size = NSSize(width: 18, height: 18)
                image.isTemplate = true
                button.image = image
            } else {
                button.image = NSImage(systemSymbolName: "ant.circle.fill", accessibilityDescription: "Seahorse")
            }
            
            button.action = #selector(handleButtonClick(_:))
            button.target = self
            // Listen for both left and right clicks
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }
    
    private func setupObservers() {
        // Observe batch parsing service to update menu if needed
        batchParsingService.$isRunning
            .receive(on: RunLoop.main)
            .sink { [weak self] isRunning in
                self?.updateStatusIcon(isRunning: isRunning)
            }
            .store(in: &cancellables)
            
        // Observe item added notification for feedback
        NotificationCenter.default.publisher(for: NSNotification.Name("SeahorseItemAdded"))
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.performFeedback(sound: "Glass")
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .seahorseDuplicateBookmarkDetected)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.performFeedback(sound: "Tink")
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .seahorseBookmarkRefreshed)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.performFeedback(sound: "Pop")
            }
            .store(in: &cancellables)
    }
    
    private func performFeedback(sound: String) {
        // 1. Shake Animation
        shakeIcon()
        
        // 2. Sound/Haptic (if enabled)
        if UserDefaults.standard.bool(forKey: "enableCopyFeedback") {
            // Play system sound
            NSSound(named: sound)?.play()
            // Haptic feedback
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .default)
        }
    }
    
    private func shakeIcon() {
        guard let button = statusItem.button else { return }
        
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.4
        animation.values = [-5, 5, -3, 3, -2, 2, 0]
        
        button.layer?.add(animation, forKey: "shake")
    }
    
    private func updateStatusIcon(isRunning: Bool) {
        guard let button = statusItem.button else { return }
        // Keep the same icon for now
        if let image = NSImage(named: "seahorse_icon") {
            image.size = NSSize(width: 18, height: 18)
            image.isTemplate = true
            button.image = image
        } else {
            button.image = NSImage(systemSymbolName: "ant.circle.fill", accessibilityDescription: "Seahorse")
        }
    }
    
    @objc private func handleButtonClick(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        
        if event?.type == .rightMouseUp {
            // Right click: Show Menu
            showMenu()
        } else {
            // Left click (or others): Toggle Window
            toggleWindow()
        }
    }
    
    private func toggleWindow() {
        // Activate app and set policy to regular (Dock icon visible)
        NSApplication.shared.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        // Find the main window
        guard let window = NSApp.windows.first(where: { $0.canBecomeKey }) else { return }

        // Show and activate the window
        window.makeKeyAndOrderFront(nil)

        // Force the window to the front of all other applications
        // This is more aggressive than makeKeyAndOrderFront
        window.orderFrontRegardless()

        // Also ensure the window level is correct (normal window level)
        window.level = .floating
        window.level = .normal
    }
    
    private func showMenu() {
        let menu = NSMenu()
        
        // Quick Actions
        menu.addItem(withTitle: Localization.string("Add Bookmark"), action: #selector(addBookmark), keyEquivalent: "b").target = self
        menu.addItem(withTitle: Localization.string("Add Image"), action: #selector(addImage), keyEquivalent: "i").target = self
        menu.addItem(withTitle: Localization.string("Add Note"), action: #selector(addNote), keyEquivalent: "n").target = self
        
        menu.addItem(NSMenuItem.separator())
        
        // Services
        let parsingTitle = Localization.string(batchParsingService.isRunning ? "Pause Parsing" : "Start Parsing")
        menu.addItem(withTitle: parsingTitle, action: #selector(toggleParsing), keyEquivalent: "").target = self
        
        if batchParsingService.isRunning {
            let statsItem = NSMenuItem(title: Localization.format("Parsing: %lld/%lld", batchParsingService.completedCount, batchParsingService.totalCount), action: nil, keyEquivalent: "")
            statsItem.isEnabled = false
            menu.addItem(statsItem)
        }
        
        menu.addItem(NSMenuItem.separator())
        
        // App Controls
        menu.addItem(withTitle: Localization.string("Open Seahorse"), action: #selector(openApp), keyEquivalent: "o").target = self
        // AppKit adds a gear icon to the openSettings: action on macOS 26.
        menu.addItem(withTitle: Localization.string("Settings..."), action: #selector(openAppSettings), keyEquivalent: ",").target = self
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: Localization.string("Quit"), action: #selector(quitApp), keyEquivalent: "q").target = self
        
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil // Clear it so left click doesn't show it next time
    }
    
    // MARK: - Actions
    
    @objc private func addBookmark() {
        openApp()
        NotificationCenter.default.post(name: NSNotification.Name("ShowAddBookmark"), object: nil)
    }
    
    @objc private func addImage() {
        openApp()
        NotificationCenter.default.post(name: NSNotification.Name("ShowAddImage"), object: nil)
    }
    
    @objc private func addNote() {
        openApp()
        NotificationCenter.default.post(name: NSNotification.Name("ShowAddText"), object: nil)
    }
    
    @objc private func toggleParsing() {
        if batchParsingService.isRunning {
            batchParsingService.pause()
        } else {
            batchParsingService.start()
        }
    }
    
    @objc private func openApp() {
        NSApp.activate(ignoringOtherApps: true)

        guard let window = NSApp.windows.first(where: { $0.canBecomeKey }) else { return }
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        window.level = .floating
        window.level = .normal
    }
    
    @objc private func openAppSettings() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
#endif
