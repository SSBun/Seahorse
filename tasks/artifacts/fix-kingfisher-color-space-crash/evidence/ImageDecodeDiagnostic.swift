import AppKit
import Kingfisher

// 独立运行诊断程序，使用应用构建出的 Kingfisher，不接触真实资料库或缓存。
@main
struct ImageDecodeDiagnostic {
    static func rgba(_ image: CGImage) -> [UInt8] {
        let context = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8,
                                bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: 16, height: 16))
        return Array(UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self), count: 1024))
    }

    static func main() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("seahorse-image-diagnostic-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let cache = try ImageCache(name: "diagnostic", cacheDirectoryURL: root)
        let white: [CGFloat] = [0.95047, 1, 1.08883]
        let range: [CGFloat] = [-128, 127, -128, 127]
        let lab = CGColorSpace(labWhitePoint: white, blackPoint: nil, range: range)!
        let variants: [(String, CGColorSpace, Int, Int, CGImageAlphaInfo)] = [
            ("Lab", lab, 8, 3, .none),
            ("RGB", CGColorSpaceCreateDeviceRGB(), 8, 4, .premultipliedLast),
            ("Gray", CGColorSpaceCreateDeviceGray(), 8, 1, .none),
            ("Gray16Alpha", CGColorSpaceCreateDeviceGray(), 16, 2, .premultipliedLast)
        ]
        for (name, space, bits, channels, alpha) in variants {
            let bytesPerRow = 16 * channels * bits / 8
            let data = Data(repeating: 128, count: bytesPerRow * 16)
            let cg = CGImage(width: 16, height: 16, bitsPerComponent: bits,
                             bitsPerPixel: channels * bits, bytesPerRow: bytesPerRow,
                             space: space, bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue),
                             provider: CGDataProvider(data: data as CFData)!, decode: nil,
                             shouldInterpolate: false, intent: .defaultIntent)!
            let original = NSImage(cgImage: cg, size: NSSize(width: 16, height: 16))
            let decoded = original.kf.decoded(scale: 1)
            guard let output = decoded.cgImage(forProposedRect: nil, context: nil, hints: nil),
                  output.width == 16, output.height == 16 else { fatalError("\(name) 解码失败") }
            let expectedPixels = rgba(cg)
            let pixelDifference = zip(expectedPixels, rgba(output)).map { abs(Int($0) - Int($1)) }.max()!
            guard pixelDifference <= 2 else { fatalError("\(name) 直接解码颜色或透明度改变：\(pixelDifference)") }
            print("\(name)：直接解码成功，\(output.width) × \(output.height)，颜色模型 \(output.colorSpace!.model.rawValue)，RGBA 最大差 \(pixelDifference)")
            guard let tiff = original.tiffRepresentation,
                  let restored = NSImage(data: tiff),
                  let restoredCG = restored.cgImage(forProposedRect: nil, context: nil, hints: nil)
            else { fatalError("\(name) TIFF 序列化失败") }
            print("\(name)：TIFF 读回颜色模型 \(restoredCG.colorSpace!.model.rawValue)")
            try await cache.storeToDisk(tiff, forKey: name)
            let cached: NSImage? = try await withCheckedThrowingContinuation { continuation in
                cache.retrieveImageInDiskCache(forKey: name, options: [.backgroundDecode], callbackQueue: .untouch) {
                    continuation.resume(with: $0)
                }
            }
            guard let cached,
                  let cachedCG = cached.cgImage(forProposedRect: nil, context: nil, hints: nil),
                  cachedCG.width == 16, cachedCG.height == 16
            else { fatalError("\(name) 磁盘缓存解码失败") }
            let cachedDifference = zip(expectedPixels, rgba(cachedCG)).map { abs(Int($0) - Int($1)) }.max()!
            guard cachedDifference <= 2 else { fatalError("\(name) 缓存解码颜色或透明度改变：\(cachedDifference)") }
            print("\(name)：磁盘缓存后台解码成功，\(cachedCG.width) × \(cachedCG.height)，RGBA 最大差 \(cachedDifference)")
        }
    }
}
