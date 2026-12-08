import SwiftUI
import AppKit

// 仅隔离真实语言管理器的原生菜单副作用；场景locale链路和Text保持原生实现。
@MainActor
final class MainMenuLocalization {
    static let shared = MainMenuLocalization()
    func start() {}
    func refresh() {}
}

@MainActor
func record(_ line: String) {
    let url = URL(fileURLWithPath: ProcessInfo.processInfo.environment["PROBE_OUTPUT"]!)
        .appendingPathComponent("scene-probe.log")
    let data = Data((line + "\n").utf8)
    if FileManager.default.fileExists(atPath: url.path), let file = try? FileHandle(forWritingTo: url) {
        try? file.seekToEnd()
        try? file.write(contentsOf: data)
        try? file.close()
    } else {
        try? data.write(to: url)
    }
}

struct ProbeLabels: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Details")
            Text("Notes")
            Text("Metadata")
            Text("Preview Image")
            Text("Generate Cover")
        }
        .font(.title2)
        .padding(20)
        .foregroundStyle(.black)
        .background(.white)
    }
}

struct ProbeDetail: View {
    @Environment(\.locale) private var locale
    var body: some View {
        ProbeLabels()
            .onAppear { render() }
            .onChange(of: locale.identifier) { _, _ in render() }
    }
    @MainActor private func render() {
        record("详情窗口locale=" + locale.identifier)
        let renderer = ImageRenderer(content: ProbeLabels().environment(\.locale, locale))
        if let cg = renderer.cgImage {
            let png = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])
            let path = URL(fileURLWithPath: ProcessInfo.processInfo.environment["PROBE_OUTPUT"]!)
                .appendingPathComponent("labels-\(locale.identifier).png")
            try? png?.write(to: path)
        }
    }
}

@main
struct LanguageSceneProbe: App {
    @StateObject private var languageManager = LanguageManager.shared
    var body: some Scene {
        Window("Probe", id: "main") {
            ProbeController()
        }
        Window(Localization.string("Item Detail"), id: "item-detail") {
            ProbeDetail().environment(\.locale, languageManager.locale)
        }
    }
}

struct ProbeController: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        Text("语言诊断")
            .task {
                record("启动语言=" + LanguageManager.shared.appLanguage.rawValue)
                openWindow(id: "item-detail")
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    if ProcessInfo.processInfo.environment["PROBE_REMOVE_TRANSLATIONS"] == "1",
                       Bundle.main.bundleIdentifier == "local.seahorse.language-scene-probe",
                       let resources = Bundle.main.resourceURL {
                        for code in ["en", "zh-Hans", "zh-Hant", "ja", "ko"] {
                            try? FileManager.default.removeItem(at: resources.appendingPathComponent(code + ".lproj"))
                        }
                        record("仅删除隔离诊断app的翻译资源，模拟运行产物被清理")
                    }
                    LanguageManager.shared.appLanguage = .simplifiedChinese
                    record("切换语言=" + LanguageManager.shared.appLanguage.rawValue)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    NSApplication.shared.terminate(nil)
                }
            }
    }
}
