import AppKit
import SwiftUI
@testable import Seahorse

@MainActor
final class ProbeCopyMonitor: ObservableObject {
    static let shared = ProbeCopyMonitor()
    @Published var isEnabled = true
    @Published var hasAccessibilityPermission = true
    @Published var enableFeedback = true
    @Published var timeWindow = 0.4
}

@main
struct NativeSettingsProbe {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        precondition(Bundle.main.bundleIdentifier == "com.csl.seahorse.native-settings-probe")
        let parent = URL(fileURLWithPath:"/tmp/seahorse-native-settings-probe",isDirectory:true)
        try! FileManager.default.createDirectory(at:parent,withIntermediateDirectories:true)
        UserDefaults.standard.set(try! parent.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil),forKey:"seahorse.storage.bookmarkData")
        let expected = parent.appendingPathComponent("Seahorse",isDirectory:true)
        try! FileManager.default.createDirectory(at:expected,withIntermediateDirectories:true)
        let root = StorageManager.shared.getStorageRoot()
        let a = try! FileManager.default.attributesOfItem(atPath:expected.path)
        let b = try! FileManager.default.attributesOfItem(atPath:root.path)
        precondition((a[.systemNumber] as! NSNumber) == (b[.systemNumber] as! NSNumber) && (a[.systemFileNumber] as! NSNumber) == (b[.systemFileNumber] as! NSNumber))
        let evidence = URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
        try! JSONSerialization.data(withJSONObject:["bundleID":Bundle.main.bundleIdentifier!,"actualStorageRoot":root.path,"guardBeforeViews":true],options:[.prettyPrinted,.sortedKeys]).write(to:evidence.appendingPathComponent("probe-isolation.json"))
        UserDefaults.standard.set("简体中文",forKey:"app_language")
        UserDefaults.standard.set(false,forKey:"copyMonitorEnabled")
        UserDefaults.standard.set(true,forKey:"ai_auto_parsing_enabled")
        UserDefaults.standard.set(true,forKey:"ai_auto_parsing_create_tags")
        UserDefaults.standard.set(false,forKey:"seahorse.mcp.enabled")
        UserDefaults.standard.set("fixture-external-token",forKey:"seahorse.mcp.externalToken")
        UserDefaults.standard.set("fixture-internal-token",forKey:"seahorse.mcp.internalToken")
        UserDefaults.standard.set(Data("[]".utf8),forKey:"ai_agent_providers")
        let database = MockDatabase()
        let bookmark = Bookmark(title:"Native control fixture",url:"about:blank",categoryId:try! database.fetchAllCategories()[0].id,isParsed:true,metadata:WebMetadata(title:"Local fixture",url:"about:blank"))
        try! database.saveBookmark(bookmark)
        let storage = DataStorage(database:database)
        let window = NSWindow(contentRect:NSRect(x:100,y:100,width:600,height:800),styleMask:[.titled,.closable,.resizable],backing:.buffered,defer:false)
        window.title = "Native Settings Probe"
        window.contentMinSize = NSSize(width:600,height:500)
        let rootView = Group {
            if CommandLine.arguments.contains("--other-panels") {
                OtherPanelsRoot(storage:storage,bookmark:bookmark,onWidth:{ window.setContentSize(NSSize(width:$0,height:800)) },onBottom:{
                    let scrolls = descendants(window.contentView!).compactMap { $0 as? NSScrollView }
                    if let scroll = scrolls.max(by:{ ($0.documentView?.bounds.height ?? 0) < ($1.documentView?.bounds.height ?? 0) }), let document = scroll.documentView {
                        let y = document.isFlipped ? max(0,document.bounds.height-scroll.contentSize.height) : 0
                        scroll.contentView.scroll(to:NSPoint(x:0,y:y))
                        scroll.reflectScrolledClipView(scroll.contentView)
                    }
                })
            } else {
                ProbeRoot(storage:storage,evidence:evidence,onAppearance:{ window.appearance = NSAppearance(named:$0 == .dark ? .darkAqua : .aqua) })
            }
        }
        window.contentView = NSHostingView(rootView:rootView)
        window.orderFront(nil)
        app.run()
    }
    @MainActor static func descendants(_ view:NSView) -> [NSView] { [view]+view.subviews.flatMap { descendants($0) } }
}

private struct OtherPanelsRoot: View {
    @ObservedObject var storage: DataStorage
    let bookmark: Bookmark
    let onWidth: (CGFloat) -> Void
    let onBottom: () -> Void
    @State private var page = 0
    @State private var itemState = ItemDetailState()

    var body: some View {
        VStack(spacing:0) {
            HStack {
                Button("Bookmark") { page = 0; onWidth(600) }
                Button("Image") { page = 1; onWidth(600) }
                Button("Text") { page = 2; onWidth(600) }
                Button("Detail") { page = 3; onWidth(900) }
                Button("Bottom",action:onBottom)
            }.padding(8)
            Group {
                switch page {
                case 0: AddBookmarkView()
                case 1: AddImageView()
                case 2: AddTextView()
                default: ItemDetailView(item:AnyCollectionItem(bookmark))
                }
            }
            .environmentObject(storage)
            .environment(itemState)
            .environmentObject(ImageGenerationService.shared)
            .environment(\.locale,Locale(identifier:"zh-Hans"))
        }
    }
}

private struct ProbeRoot: View {
    @ObservedObject var storage: DataStorage
    let evidence: URL
    let onAppearance: (ColorScheme) -> Void
    @ObservedObject private var language = LanguageManager.shared
    @ObservedObject private var copy = ProbeCopyMonitor.shared
    @State private var page = 2

    var body: some View {
        VStack(spacing:0) {
            HStack {
                ForEach(AppLanguage.allCases) { value in
                    Button(value.rawValue) { language.appLanguage = value }
                }
            }.padding(8)
            HStack {
                Button("Basic") { page = 0 }
                Button("AI") { page = 1 }
                Button("Advanced") { page = 2 }
                Button("Permission") { copy.hasAccessibilityPermission.toggle() }
                Button("MCP busy") { MCPSettings.shared.status = MCPSettings.shared.status == .restarting ? .stopped : .restarting }
                Button("Light") { onAppearance(.light) }
                Button("Dark") { onAppearance(.dark) }
                Button("State") { saveState() }
            }.padding(6)
            Group {
                switch page {
                case 0: BasicSettingsView()
                case 1: AISettingsView()
                default: AdvancedSettingsView()
                }
            }
            .environmentObject(storage)
            .environment(\.locale,language.locale)
            .toggleStyle(.switch)
        }
    }

    private func saveState() {
        let state:[String:Any] = ["page":page,"language":language.appLanguage.code,
            "copyEnabled":copy.isEnabled,"permission":copy.hasAccessibilityPermission,"feedback":copy.enableFeedback,
            "autoColumns":AppearanceManager.shared.isAutoColumnCount,
            "autoParsing":AISettings.shared.autoParsingEnabled,"newTags":AISettings.shared.autoParsingCreateTags,
            "mcpEnabled":MCPSettings.shared.isEnabled,"mcpStatus":MCPSettings.shared.status.rawValue]
        try! JSONSerialization.data(withJSONObject:state,options:[.prettyPrinted,.sortedKeys]).write(to:evidence.appendingPathComponent("probe-state.json"))
    }
}
