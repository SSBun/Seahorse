#if os(macOS)
import SwiftUI

struct OrganizationSettingsView: View {
    @State private var selection = Section.categories

    private enum Section: Hashable {
        case categories
        case tags
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Picker("Organization", selection: $selection) {
                Text(L10n.category).tag(Section.categories)
                Text(L10n.tag).tag(Section.tags)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 260, alignment: .leading)
            .padding(.horizontal, 30)
            .padding(.top, 20)

            ZStack {
                CategoryManagementView()
                    .opacity(selection == .categories ? 1 : 0)
                    .allowsHitTesting(selection == .categories)
                    .disabled(selection != .categories)
                    .accessibilityHidden(selection != .categories)
                TagManagementView()
                    .opacity(selection == .tags ? 1 : 0)
                    .allowsHitTesting(selection == .tags)
                    .disabled(selection != .tags)
                    .accessibilityHidden(selection != .tags)
            }
        }
    }
}
#endif
