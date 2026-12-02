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
                    .padding(40)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
        .sheet(isPresented: $showingChangelog) {
            ChangelogPanelView(version: updateManager.currentVersion)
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
                Text("Version \(updateManager.currentVersion) (\(updateManager.buildNumber))")
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }

            Link(destination: URL(string: "https://github.com/SSBun/Seahorse")!) {
                Label("SSBun/Seahorse on GitHub", systemImage: "link")
            }

            Divider()
                .frame(maxWidth: 280)

            VStack(spacing: 12) {
                Text("Updates")
                    .font(.headline)
                Menu("Updates", systemImage: "arrow.triangle.2.circlepath") {
                    Button("Check for Updates") {
                        updateManager.checkForUpdates()
                    }
                    Button("Show Changelog") {
                        showingChangelog = true
                    }
                }
                .fixedSize()
            }
        }
        .multilineTextAlignment(.center)
    }
}
#endif
