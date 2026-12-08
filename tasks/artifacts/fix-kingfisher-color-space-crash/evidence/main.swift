import AppKit

// 用最小 Lab 图片重现日志中的 Core Graphics 输出颜色空间错误。
let whitePoint: [CGFloat] = [0.95047, 1, 1.08883]
let range: [CGFloat] = [-128, 127, -128, 127]
let space = CGColorSpace(labWhitePoint: whitePoint, blackPoint: nil, range: range)!
let data = Data(repeating: 128, count: 16 * 16 * 3)
let image = CGImage(width: 16, height: 16, bitsPerComponent: 8, bitsPerPixel: 24,
                    bytesPerRow: 48, space: space, bitmapInfo: [],
                    provider: CGDataProvider(data: data as CFData)!, decode: nil,
                    shouldInterpolate: false, intent: .defaultIntent)!
print("输入：Lab，16 × 16，8 bit")
GraphicsContext.begin(size: CGSize(width: 16, height: 16), scale: 1)
let context = GraphicsContext.current(size: CGSize(width: 16, height: 16), scale: 1,
                                      inverting: false, cgImage: image)
guard let context else { fatalError("无法创建上下文") }
context.draw(image, in: CGRect(x: 0, y: 0, width: 16, height: 16))
guard let output = context.makeImage() else { fatalError("无法输出图片") }
GraphicsContext.end()
print("输出：\(output.width) × \(output.height)，颜色模型 \(output.colorSpace!.model.rawValue)")
