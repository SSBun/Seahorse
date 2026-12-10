#if os(macOS)
//
//  SettingsView.swift
//  Seahorse
//
//  Created by caishilin on 2025/11/14.
//

import SwiftUI

enum SettingsTab: String, CaseIterable, Identifiable {
    case basic = "Basic"
    case organization = "Organization"
    case ai = "AI"
    case advanced = "Advanced"
    case about = "About"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .basic: return "gearshape"
        case .organization: return "folder.badge.gearshape"
        case .ai: return "sparkles"
        case .advanced: return "slider.horizontal.3"
        case .about: return "info.circle"
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @State private var selectedTab: SettingsTab = .basic
    @State private var contentHeights: [SettingsContentPage: CGFloat] = [:]
    @State private var organizationPage = SettingsContentPage.category

    private var preferredHeight: CGFloat {
        switch selectedTab {
        case .basic: return contentHeights[.basic] ?? 500
        case .organization:
            return (contentHeights[organizationPage] ?? 500) + (contentHeights[.organizationHeader] ?? 44)
        case .ai: return contentHeights[.ai] ?? 500
        case .advanced: return contentHeights[.advanced] ?? 500
        case .about: return contentHeights[.about] ?? 400
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            BasicSettingsView()
                .environmentObject(dataStorage)
                .tabItem {
                    Label(L10n.basic, systemImage: "gearshape")
                }
                .tag(SettingsTab.basic)

            OrganizationSettingsView()
                .environmentObject(dataStorage)
                .tabItem {
                    Label("Organization", systemImage: "folder.badge.gearshape")
                }
                .tag(SettingsTab.organization)

            AISettingsView()
                .tabItem {
                    Label("AI", systemImage: "sparkles")
                }
                .tag(SettingsTab.ai)

            AdvancedSettingsView()
                .environmentObject(dataStorage)
                .tabItem {
                    Label("Advanced", systemImage: "slider.horizontal.3")
                }
                .tag(SettingsTab.advanced)

            AboutSettingsView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
                .tag(SettingsTab.about)
        }
        .toggleStyle(LeadingSettingsToggleStyle())
        .frame(width: 600)
        .frame(minHeight: 1, idealHeight: 500, maxHeight: .infinity)
        .onPreferenceChange(SettingsContentHeightsKey.self) { contentHeights = $0 }
        .onPreferenceChange(SettingsOrganizationPageKey.self) { page in
            if let page { organizationPage = page }
        }
        .background(SettingsWindowSizing(contentHeight: preferredHeight, usesMaximumHeight: selectedTab != .about))
    }
}

#Preview {
    SettingsView()
        .environmentObject(DataStorage.shared)
}
#endif
