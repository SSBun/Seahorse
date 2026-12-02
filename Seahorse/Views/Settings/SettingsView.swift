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

    var title: String {
        switch self {
        case .basic: return L10n.basic
        case .organization: return "Organization"
        case .ai: return "AI"
        case .advanced: return "Advanced"
        case .about: return "About"
        }
    }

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
    @State private var selectedTab: SettingsTab? = .basic

    var body: some View {
        NavigationSplitView {
            List(SettingsTab.allCases, selection: $selectedTab) { tab in
                Label(tab.title, systemImage: tab.icon)
                    .tag(tab)
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 170, ideal: 190, max: 230)
        } detail: {
            Group {
                switch selectedTab ?? .basic {
                case .basic:
                    BasicSettingsView()
                case .organization:
                    OrganizationSettingsView()
                case .ai:
                    AISettingsView()
                case .advanced:
                    AdvancedSettingsView()
                case .about:
                    AboutSettingsView()
                }
            }
            .frame(minWidth: 560, maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle((selectedTab ?? .basic).title)
        }
        .navigationSplitViewStyle(.balanced)
        .toggleStyle(LeadingSettingsToggleStyle())
        .frame(minWidth: 760, idealWidth: 840, minHeight: 560, idealHeight: 620)
    }
}

#Preview {
    SettingsView()
        .environmentObject(DataStorage.shared)
}
#endif
