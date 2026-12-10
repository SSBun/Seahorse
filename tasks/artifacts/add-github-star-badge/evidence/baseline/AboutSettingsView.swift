#if os(macOS)
import AppKit
import SwiftUI

struct AboutSettingsView: View {
    @StateObject private var updateManager = UpdateManager.shared
    @State private var showingChangelog = false

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                aboutContent
                    .padding(30)
                    .settingsContentHeight(.about)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
        .sheet(isPresented: $showingChangelog) {
            ChangelogPanelView(version: updateManager.currentVersion)
                .liveAppLanguage()
        }
    }

    private var aboutContent: some View {
        VStack(spacing: 20) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath))
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 96, height: 96)
                .accessibilityLabel("Seahorse App Icon")

            VStack(spacing: 6) {
                Text("Seahorse")
                    .font(.largeTitle.bold())
                HStack(spacing: 8) {
                    Menu("Updates", systemImage: "arrow.triangle.2.circlepath") {
                        Button("Check for Updates") {
                            updateManager.checkForUpdates()
                        }
                        Button("Show Changelog") {
                            showingChangelog = true
                        }
                    }
                    .labelStyle(.iconOnly)
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .help("Updates")
                    .accessibilityLabel("Updates")

                    Text("Version \(updateManager.currentVersion) (\(updateManager.buildNumber))")
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }

            Link(destination: URL(string: "https://github.com/SSBun/Seahorse")!) {
                Label("SSBun/Seahorse on GitHub", systemImage: "link")
            }

        }
        .multilineTextAlignment(.center)
    }
}
#endif
