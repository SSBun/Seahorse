#if os(macOS)
import AppKit
import Darwin

@MainActor
func runGridBenchmarkIfRequested() async {
    guard let basePath = UserDefaults.standard.string(forKey: "seahorseGridBenchmarkRun") else { return }
    let files = FileManager.default
    func mainWindow() -> NSWindow? {
        NSApp.windows.first(where: { $0.isVisible && $0.frame.width > 600 })
    }
    for _ in 0..<120 {
        if let window = mainWindow() {
            let frame = NSRect(x: 150, y: 220, width: 1733, height: 1138)
            window.setFrame(frame, display: true)
            break
        }
        try? await Task.sleep(for: .milliseconds(25))
    }
    for _ in 0..<500 {
        if files.fileExists(atPath: basePath + ".trigger") { break }
        do { try await Task.sleep(for: .milliseconds(20)) } catch { return }
    }
    guard files.fileExists(atPath: basePath + ".trigger"),
          let window = mainWindow(), let root = window.contentView else { return }
    func scrollViews(_ view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
    }
    let candidates = scrollViews(root)
    guard let scrollView = candidates.max(by: { $0.frame.width < $1.frame.width }), scrollView.frame.width > 600 else {
        try? Data("No grid NSScrollView. Widths: \(candidates.map { $0.frame.width })".utf8).write(to: URL(fileURLWithPath: basePath + ".error"))
        return
    }
    let steps = 240
    let hz = 60.0
    let delta: Int32 = -40
    let source = CGEventSource(stateID: .privateState)
    func post(_ delta: Int32, phase: Int64, momentum: Int64 = 0) {
        let event = CGEvent(scrollWheelEvent2Source: source, units: .pixel, wheelCount: 1, wheel1: delta, wheel2: 0, wheel3: 0)!
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: phase)
        event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: momentum)
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        scrollView.scrollWheel(with: NSEvent(cgEvent: event)!)
    }
    let startTicks = mach_absolute_time()
    let start = ProcessInfo.processInfo.systemUptime
    let startY = scrollView.contentView.bounds.origin.y
    for index in 0..<steps {
        let delay = start + Double(index) / hz - ProcessInfo.processInfo.systemUptime
        do { try await Task.sleep(for: .seconds(max(delay, 0.0001))) } catch { return }
        switch index {
        case 0:
            post(delta, phase: 1)
        case 1..<120:
            post(delta, phase: 2)
        case 120:
            post(0, phase: 4)
            post(delta, phase: 0, momentum: 1)
        default:
            post(delta + Int32((index - 120) / 6), phase: 0, momentum: 2)
        }
    }
    post(0, phase: 0, momentum: 3)
    let endTicks = mach_absolute_time()
    try? await Task.sleep(for: .milliseconds(500))
    let output: [String: Any] = ["scroll_start_ticks": startTicks, "scroll_end_ticks": endTicks, "steps": steps, "hz": hz, "delta": delta,
                                "start_y": startY, "end_y": scrollView.contentView.bounds.origin.y, "viewport_width": scrollView.frame.width]
    if let data = try? JSONSerialization.data(withJSONObject: output) {
        try? data.write(to: URL(fileURLWithPath: basePath + ".driver.json"), options: .atomic)
    }
}
#endif
