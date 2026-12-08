import Foundation
import CoreGraphics
import Darwin

setbuf(stdout, nil)

let windowID = CGWindowID(CommandLine.arguments[1])!
let duration = Double(CommandLine.arguments[2]) ?? 5
let start = ProcessInfo.processInfo.systemUptime
print("seconds,x,y,width,height")
while ProcessInfo.processInfo.systemUptime - start < duration {
    if let info = CGWindowListCopyWindowInfo(.optionIncludingWindow, windowID) as? [[String: Any]],
       let bounds = info.first?[kCGWindowBounds as String] as? [String: Any],
       let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary) {
        print(String(format: "%.6f,%.1f,%.1f,%.1f,%.1f", ProcessInfo.processInfo.systemUptime - start, frame.minX, frame.minY, frame.width, frame.height))
    }
    Thread.sleep(forTimeInterval: 1.0 / 120.0)
}
