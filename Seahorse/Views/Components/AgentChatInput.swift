#if os(macOS)
import AppKit
import SwiftUI

/// 使用原生文本视图保留换行、选区和输入法行为，仅将 Command-Return 用于发送。
struct AgentChatInput: NSViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool
    let onSend: () -> Void

    @Environment(\.locale) private var locale

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true

        let textView = ChatTextView()
        textView.isRichText = false
        textView.drawsBackground = false
        textView.font = .preferredFont(forTextStyle: .body)
        textView.textColor = .labelColor
        textView.textContainerInset = .zero
        textView.textContainer?.lineFragmentPadding = 0
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = true
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.delegate = context.coordinator
        textView.setAccessibilityLabel(Localization.string("Message", locale: locale))
        textView.string = text
        textView.wantsFocus = isFocused
        textView.onSend = onSend
        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        (scrollView.documentView as? NSTextView)?.setAccessibilityLabel(Localization.string("Message", locale: locale))
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? ChatTextView else { return }
        if textView.string != text { textView.string = text }
        textView.onSend = onSend
        textView.wantsFocus = isFocused
        if isFocused, let window = textView.window, window.firstResponder !== textView {
            DispatchQueue.main.async { [weak textView] in
                guard let textView, textView.wantsFocus else { return }
                textView.window?.makeFirstResponder(textView)
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: AgentChatInput

        init(_ parent: AgentChatInput) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }

        func textDidBeginEditing(_ notification: Notification) {
            parent.isFocused = true
        }

        func textDidEndEditing(_ notification: Notification) {
            parent.isFocused = false
        }
    }
}

private final class ChatTextView: NSTextView {
    var onSend: () -> Void = {}
    var wantsFocus = false

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard wantsFocus else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, self.wantsFocus else { return }
            self.window?.makeFirstResponder(self)
        }
    }

    override func keyDown(with event: NSEvent) {
        if (event.keyCode == 36 || event.keyCode == 76),
           event.modifierFlags.contains(.command), !hasMarkedText() {
            onSend()
            return
        }
        super.keyDown(with: event)
    }
}
#endif
