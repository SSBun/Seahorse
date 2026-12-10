#if os(macOS)
import SwiftUI

/// Keeps the switch and its label together at the leading edge.
struct LeadingSettingsToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            Toggle(isOn: configuration.$isOn) {
                configuration.label
            }
            .labelsHidden()
            .toggleStyle(.switch)
            .fixedSize()

            configuration.label
                .accessibilityHidden(true)
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}
#endif
