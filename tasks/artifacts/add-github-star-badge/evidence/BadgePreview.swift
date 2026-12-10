import AppKit
import SwiftUI

@MainActor
final class BadgeUpdateFixture: ObservableObject {
    static let shared = BadgeUpdateFixture()
    let currentVersion = "1.0"
    let buildNumber = "1"
    func checkForUpdates() {}
}

@main
struct BadgePreview {
    @MainActor static func main() {
        precondition(Bundle.main.bundleIdentifier == "com.csl.seahorse.star-badge-preview")
        let output = URL(fileURLWithPath:CommandLine.arguments[1])
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        let window = NSWindow(contentRect:NSRect(x:100,y:100,width:600,height:620),styleMask:[.titled,.closable,.resizable],backing:.buffered,defer:false)
        window.title = "GitHub Star Badge Preview"
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named:.aqua)
        window.contentView = NSHostingView(rootView:PreviewRoot(onTheme:{ window.appearance = NSAppearance(named:$0 ? .darkAqua : .aqua) },onOpen:{ url in
            try? url.absoluteString.write(to:output.appendingPathComponent("opened-url.txt"),atomically:true,encoding:.utf8)
        }))
        window.makeKeyAndOrderFront(nil)
        app.run()
    }
}

private struct PreviewRoot: View {
    let onTheme:(Bool)->Void
    let onOpen:(URL)->Void
    @State private var language = "zh-Hans"
    var body: some View {
        VStack(spacing:0) {
            HStack {
                ForEach(["en","zh-Hans","zh-Hant","ja","ko"],id:\.self) { code in
                    Button(code) { language = code }
                }
                Button("Light") { onTheme(false) }
                Button("Dark") { onTheme(true) }
            }
            .padding(10)
            AboutSettingsView()
                .environment(\.locale,Locale(identifier:language))
                .environment(\.openURL,OpenURLAction { url in onOpen(url);return .handled })
        }
    }
}
