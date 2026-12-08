import Darwin
import Foundation
import Synchronization

// 捕获当前被测 fetchMetadata 的观察点，保持 URLSession 与解析实现原样。
enum BenchmarkPhase { case network }
private let phases = Mutex<[String: UInt64]>([:])
func DLog(_ message: @autoclosure () -> String, category: BenchmarkPhase) {
    let timestamp = DispatchTime.now().uptimeNanoseconds
    let message = message()
    for (label, prefix) in [("request", "OGP: fetch start"), ("response", "OGP: response ok"), ("parsed", "OGP: parsed title")] where message.hasPrefix(prefix) {
        phases.withLock { $0[label] = timestamp }
    }
}

@main struct MetadataBenchmark {
    static func main() async throws {
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments.first == "http" {
            try await measureHTTP(URL(string: arguments[1])!)
        } else {
            for argument in arguments {
                let path = URL(fileURLWithPath: argument)
                let origin = ["example": "https://example.com/", "apple": "https://www.apple.com/macos/",
                              "github": "https://github.com/apple/swift", "shadcn": "https://ui.shadcn.com/",
                              "tophub": "https://tophub.today/"][path.deletingPathExtension().lastPathComponent]!
                try measureHTML(at: path, origin: URL(string: origin)!)
            }
            try verifyFallbacks()
        }
    }

    @inline(never) static func baseline(_ html: String, _ url: URL) -> WebMetadata {
        BaselineOpenGraphService.shared.parseMetadata(html: html, baseURL: url)
    }

    @inline(never) static func optimized(_ html: String, _ url: URL) -> WebMetadata {
        WebMetadataParser.parse(html, baseURL: url)
    }

    static func measureHTML(at path: URL, origin: URL) throws {
        let raw = try Data(contentsOf: path)
        let html = String(data: raw, encoding: .utf8)!
        let oldResult = baseline(html, origin)
        let newResult = optimized(html, origin)
        guard oldResult == newResult else { throw ValidationError("Metadata differs: \(path.lastPathComponent) \(oldResult) \(newResult)") }
        func samples(count: Int, _ parse: (String, URL) -> WebMetadata) throws -> [Double] {
            var timings: [Double] = []
            for _ in 0..<9 {
                var checksum = 0
                let start = clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)
                for _ in 0..<count {
                    let fields = parse(html, origin)
                    checksum += fields.title?.utf8.count ?? 0
                    checksum += fields.description?.utf8.count ?? 0
                    checksum += fields.imageURL?.utf8.count ?? 0
                    checksum += fields.faviconURL?.utf8.count ?? 0
                }
                timings.append(Double(clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) - start) / Double(count) / 1_000)
                guard checksum > 0 else { throw ValidationError("Empty result") }
            }
            return timings
        }
        let old = try samples(count: path.lastPathComponent == "tophub.html" ? 1 : 5, baseline)
        let new = try samples(count: 2_000, optimized)
        try emit(["site": path.lastPathComponent, "htmlBytes": raw.count,
                  "baselineMicroseconds": old, "optimizedMicroseconds": new,
                  "speedup": old.sorted()[4] / new.sorted()[4], "resultIdentical": true,
                  "metadata": JSONSerialization.jsonObject(with: JSONEncoder().encode(newResult))])
    }

    private static func verifyFallbacks() throws {
        let base = URL(string: "https://fixtures.example/articles/page")!
        let fallbackIcon = "https://fixtures.example/favicon.ico"
        let document = """
            <!doctype html><HTML><HEAD>
            <!-- <meta property="og:title" content="Ignored"> -->
            <script>const html = '<meta property="og:title" content="Ignored">';</script>
            <template><meta property="og:title" content="Ignored"></template>
            <meta NAME="og:title" content="Name">
            <META CONTENT='Property > title' PROPERTY='og:title'>
            <meta property="og:title" content="Later">
            <meta NAME=description CONTENT=Summary>
            <meta content='../share.png' name='twitter:image'>
            <meta property='og:site_name' content='Fixture'>
            <link rel="shortcut icon" href="/shortcut.ico">
            <LINK HREF=/touch.png REL=apple-touch-icon>
            <link HREF='//assets.example/icon.png' REL=icon>
            <title>Fallback</title></HEAD><body><meta property='og:image' content='/ignored'></body></HTML>
            """
        let cases: [(String, WebMetadata)] = [
            (document, WebMetadata(title: "Property > title", description: "Summary", imageURL: "https://fixtures.example/share.png", siteName: "Fixture", faviconURL: "https://assets.example/icon.png")),
            ("<html><body><title>Fragment</title><meta name='description' content='说明'></body></html>", WebMetadata(title: "Fragment", description: "说明", faviconURL: fallbackIcon)),
            ("<head><meta property='og:title' content=''><meta name=twitter:title content='备用'><link rel='icon' href='data:,'></head>", WebMetadata(title: "备用", faviconURL: fallbackIcon)),
            ("<head><link rel='apple-touch-icon' href='/touch.png'></head>", WebMetadata(faviconURL: "https://fixtures.example/touch.png")),
            ("", WebMetadata(faviconURL: fallbackIcon))
        ]
        for (html, expected) in cases {
            guard optimized(html, base) == expected else { throw ValidationError("Fallback differs: \(html)") }
        }
        try emit(["fallbackCasesPassed": cases.count])
    }

    static func measureHTTP(_ url: URL) async throws {
        _ = try await BaselineOpenGraphService.shared.fetchMetadata(url: url)
        _ = try await OpenGraphService.shared.fetchMetadata(url: url)
        var expected: WebMetadata?
        for index in 0..<12 {
            let isBaseline = index.isMultiple(of: 2)
            phases.withLock { $0.removeAll(keepingCapacity: true) }
            let start = DispatchTime.now().uptimeNanoseconds
            let metadata = try await (isBaseline
                ? BaselineOpenGraphService.shared.fetchMetadata(url: url)
                : OpenGraphService.shared.fetchMetadata(url: url))
            let end = DispatchTime.now().uptimeNanoseconds
            if let expected, metadata != expected { throw ValidationError("HTTP metadata differs") }
            expected = metadata
            let log = phases.withLock { $0 }
            guard let request = log["request"], let response = log["response"], let parsed = log["parsed"] else { throw ValidationError("Missing phase") }
            func ms(_ delta: UInt64) -> Double { Double(delta) / 1_000_000 }
            try emit(["variant": isBaseline ? "baseline" : "optimized", "fetchMs": ms(response - request),
                      "decodeAndParseMs": ms(parsed - response), "totalMs": ms(end - start), "resultIdentical": true])
        }
    }

    static func emit(_ value: [String: Any]) throws {
        print(String(decoding: try JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]), as: UTF8.self))
    }
}

struct ValidationError: Error { let description: String; init(_ description: String) { self.description = description } }
