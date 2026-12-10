@testable import Seahorse
typealias CopyMonitor = ProbeCopyMonitor
#if os(macOS)
//
//  AdvancedSettingsView.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/03.
//

import SwiftUI

struct AdvancedSettingsView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @StateObject private var copyMonitor = CopyMonitor.shared
    @AppStorage("enableSystemNotifications") private var isNotificationEnabled: Bool = false
    @AppStorage(DataStorage.updateDuplicateBookmarkAddedDateKey) private var updateDuplicateBookmarkAddedDate = false

    @State private var showingPermissionAlert = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SettingsSection {
                    // Copy Detection Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Copy Detection")
                            .font(.system(size: 13, weight: .semibold))

                        // Enable/Disable Switch
                        Toggle(isOn: $copyMonitor.isEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Enable Copy Detection")
                                    .font(.system(size: 13, weight: .medium))

                                Text("Automatically save items when you copy the same content twice within the time window")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .accessibilityLabel("Enable Copy Detection")
                        .accessibilityHint("Automatically save items when you copy the same content twice within the time window")
                        .disabled(!copyMonitor.hasAccessibilityPermission)
                        .padding(.vertical, 8)

                        // Permission Status
                        if !copyMonitor.hasAccessibilityPermission {
                            permissionWarningView
                        } else {
                            permissionGrantedView
                        }

                        // Time Window Slider
                        if copyMonitor.isEnabled && copyMonitor.hasAccessibilityPermission {
                            Divider()
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Double Copy Time Window")
                                        .font(.system(size: 13, weight: .medium))

                                    Spacer()

                                    Text("\(copyMonitor.timeWindow, specifier: "%.1f")s")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }

                                Slider(
                                    value: $copyMonitor.timeWindow,
                                    in: 0.2...5.0,
                                    step: 0.2
                                )

                                HStack {
                                    Text("0.2s")
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)

                                    Spacer()

                                    Text("5s")
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                }

                                Text("Items will be saved when you copy the same content twice within this time window")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 8)

                            Divider()

                            // Feedback Setting
                            Toggle(isOn: $copyMonitor.enableFeedback) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Success Feedback")
                                        .font(.system(size: 13, weight: .medium))

                                    Text("Play sound and haptic feedback when an item is saved")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .accessibilityLabel("Success Feedback")
                            .accessibilityHint("Play sound and haptic feedback when an item is saved")
                        }
                    }

                    Divider()

                    // Permission Information Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Why Accessibility Permission?")
                            .font(.system(size: 13, weight: .semibold))

                        VStack(alignment: .leading, spacing: 8) {
                            permissionInfoRow(
                                icon: "keyboard",
                                title: "Global Keyboard Monitoring",
                                description: "To detect Cmd+C shortcuts even when Seahorse is in the background"
                            )

                            permissionInfoRow(
                                icon: "lock.shield",
                                title: "Privacy & Security",
                                description: "We only monitor keyboard events, not the content you type. Your privacy is protected."
                            )

                            permissionInfoRow(
                                icon: "checkmark.circle",
                                title: "System Protected",
                                description: "macOS requires explicit permission for keyboard monitoring to ensure security"
                            )
                        }
                    }
                }

                SettingsSection("Saving Items") {
                    // Duplicate Bookmark Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Duplicate Bookmarks")
                            .font(.system(size: 13, weight: .semibold))

                        Toggle(isOn: $updateDuplicateBookmarkAddedDate) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Update Added Time When Collected Again")
                                    .font(.system(size: 13, weight: .medium))

                                Text("Move the existing bookmark to the top by updating its added time without replacing its content")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .accessibilityLabel("Update Added Time When Collected Again")
                        .accessibilityHint("Move the existing bookmark to the top by updating its added time without replacing its content")
                        .padding(.vertical, 8)
                    }

                    Divider()

                    // System Notifications Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("System Notifications")
                            .font(.system(size: 13, weight: .semibold))

                        Toggle(isOn: $isNotificationEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Show Notification When Saving Items")
                                    .font(.system(size: 13, weight: .medium))

                                Text("Display a system notification at the top right when a new item is saved")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .accessibilityLabel("Show Notification When Saving Items")
                        .accessibilityHint("Display a system notification at the top right when a new item is saved")
                        .onChange(of: isNotificationEnabled) { oldValue, newValue in
                            if newValue {
                                NotificationService.shared.requestAuthorization()
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(30)
            .settingsContentHeight(.advanced)
        }
    }

    private var permissionWarningView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)

                Text("Accessibility Permission Required")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.orange)
            }

            Text("Copy detection requires Accessibility permission to monitor keyboard events globally.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)

            Button("Open System Settings") {
                openSystemSettings()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.orange.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
        )
    }

    private var permissionGrantedView: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)

            Text("Accessibility Permission Granted")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.green)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.green.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }

    private func permissionInfoRow(icon: String, title: LocalizedStringKey, description: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))

                Text(description)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func openSystemSettings() {
        // Open System Settings to Accessibility pane
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

}

#Preview {
    AdvancedSettingsView()
        .environmentObject(DataStorage.shared)
        .frame(width: 600, height: 500)
}

#endif
