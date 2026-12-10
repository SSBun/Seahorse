import AppKit
import SwiftUI

@main
struct RenderPlaceholder {
    @MainActor
    static func main() throws {
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        guard let mark = NSImage(contentsOf: root.appendingPathComponent("Seahorse/Assets.xcassets/BookmarkPlaceholderMark.imageset/bookmark-placeholder-mark.png")) else {
            fatalError("Missing placeholder mark")
        }
        mark.setName("BookmarkPlaceholderMark")
        let output = root.appendingPathComponent("tasks/artifacts/metadata-bookmark-placeholder/evidence")
        let samples: [(String, String, String, String?, CGFloat, CGFloat, ColorScheme)] = [
            ("dark", "在日常里，发现设计的可能", "https://designnotes.co/article", "Designnotes", 400, 230, .dark),
            ("light", "在日常里，发现设计的可能", "https://designnotes.co/article", "Designnotes", 400, 230, .light),
            ("compact", "构建更快、更自然的原生应用", "https://developer.apple.com", nil, 200, 96, .dark),
            ("sparse", "", "https://read.cv", nil, 260, 150, .dark),
            ("empty", "", "", nil, 260, 150, .light)
        ]
        for (name, title, url, siteName, width, height, scheme) in samples {
            let view = BookmarkPosterPlaceholder(title: title, url: url, siteName: siteName)
                .frame(width: width, height: height)
                .environment(\.colorScheme, scheme)
            let renderer = ImageRenderer(content: view)
            renderer.scale = 2
            guard let image = renderer.nsImage,
                  let tiff = image.tiffRepresentation,
                  let bitmap = NSBitmapImageRep(data: tiff),
                  let png = bitmap.representation(using: .png, properties: [:]) else {
                fatalError("Failed to render \(name)")
            }
            try png.write(to: output.appendingPathComponent("placeholder-\(name).png"))
            print("\(name): \(bitmap.pixelsWide)x\(bitmap.pixelsHigh)")
        }
    }
}
