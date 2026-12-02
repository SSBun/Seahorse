import AppKit
import CoreImage
import CoreMedia
import Darwin
import ScreenCaptureKit

final class FrameOutput: NSObject, SCStreamOutput, @unchecked Sendable {
    private let lock = NSLock()
    private var frames: [UInt64] = []
    private var statuses: [Int: Int] = [:]
    private var lastSignature: UInt64?
    private var proof: (url: URL, targetTicks: UInt64)?
    private var proofTicks: UInt64?

    func scheduleProof(at targetTicks: UInt64, url: URL) {
        lock.lock()
        defer { lock.unlock() }
        proof = (url, targetTicks)
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer buffer: CMSampleBuffer, of outputType: SCStreamOutputType) {
        guard outputType == .screen,
              let attachments = CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
              let info = attachments.first,
              let status = info[.status] as? Int else { return }
        lock.lock()
        defer { lock.unlock() }
        statuses[status, default: 0] += 1
        if status == SCFrameStatus.complete.rawValue,
           let time = info[.displayTime] as? UInt64,
           let pixels = CMSampleBufferGetImageBuffer(buffer),
           let signature = signature(of: pixels), signature != lastSignature {
            frames.append(time)
            lastSignature = signature
            if let proof, time >= proof.targetTicks {
                self.proof = nil
                let image = CIImage(cvPixelBuffer: pixels)
                do {
                    try CIContext().writePNGRepresentation(
                        of: image, to: proof.url, format: .RGBA8,
                        colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!
                    )
                    proofTicks = time
                } catch {
                    FileHandle.standardError.write(Data("Could not write the proof frame: \(error)\n".utf8))
                }
            }
        }
    }

    private func signature(of pixels: CVPixelBuffer) -> UInt64? {
        CVPixelBufferLockBaseAddress(pixels, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(pixels) else { return nil }
        let width = CVPixelBufferGetWidth(pixels)
        let height = CVPixelBufferGetHeight(pixels)
        let strideBytes = CVPixelBufferGetBytesPerRow(pixels)
        var value: UInt64 = 0xcbf29ce484222325
        for row in stride(from: height / 6, to: height * 5 / 6, by: 17) {
            for column in stride(from: width / 3, to: width * 9 / 10, by: 19) {
                value ^= UInt64(base.load(fromByteOffset: row * strideBytes + column * 4, as: UInt32.self))
                value = value &* 0x100000001b3
            }
        }
        return value
    }

    func report() -> ([UInt64], [String: Int], UInt64?) {
        lock.lock()
        defer { lock.unlock() }
        return (frames, Dictionary(uniqueKeysWithValues: statuses.map { (String($0.key), $0.value) }), proofTicks)
    }
}

@main struct CaptureBenchmark {
    @MainActor static func main() async throws {
        _ = NSApplication.shared
        _ = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID)
        let args = CommandLine.arguments
        let pid = pid_t(args[1])!
        let basePath = args[2]
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        guard let window = content.windows.first(where: {
            $0.owningApplication?.processID == pid && $0.windowLayer == 0 && $0.frame.width > 600
        }) else { fatalError("No matching window for \(pid)") }
        let output = FrameOutput()
        let configuration = SCStreamConfiguration()
        configuration.width = Int(window.frame.width / 2)
        configuration.height = Int(window.frame.height / 2)
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        configuration.showsCursor = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        let stream = SCStream(filter: SCContentFilter(desktopIndependentWindow: window), configuration: configuration, delegate: nil)
        try stream.addStreamOutput(output, type: .screen, sampleHandlerQueue: DispatchQueue(label: "benchmark.frames"))
        try await stream.startCapture()
        try await Task.sleep(for: .milliseconds(350))
        var timebase = mach_timebase_info_data_t()
        mach_timebase_info(&timebase)
        let trigger = URL(fileURLWithPath: basePath + ".trigger")
        let result = URL(fileURLWithPath: basePath + ".driver.json")
        let delay = UInt64(2_500_000_000) * UInt64(timebase.denom) / UInt64(timebase.numer)
        output.scheduleProof(at: mach_absolute_time() + delay, url: URL(fileURLWithPath: basePath + ".png"))
        try Data().write(to: trigger, options: .atomic)
        for _ in 0..<600 {
            if FileManager.default.fileExists(atPath: result.path) { break }
            if FileManager.default.fileExists(atPath: basePath + ".error") {
                try await stream.stopCapture()
                let details = try String(contentsOfFile: basePath + ".error", encoding: .utf8)
                throw NSError(domain: "GridBenchmark", code: 1, userInfo: [NSLocalizedDescriptionKey: details])
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        try await stream.stopCapture()
        let (frames, statuses, proofTicks) = output.report()
        var report = try JSONSerialization.jsonObject(with: Data(contentsOf: result)) as! [String: Any]
        report["window"] = [window.frame.width, window.frame.height]
        report["scale"] = [configuration.width, configuration.height]
        report["numer"] = timebase.numer
        report["denom"] = timebase.denom
        report["display_ticks"] = frames
        report["statuses"] = statuses
        report["proof_ticks"] = proofTicks
        print(String(decoding: try JSONSerialization.data(withJSONObject: report, options: [.sortedKeys]), as: UTF8.self))
    }
}
