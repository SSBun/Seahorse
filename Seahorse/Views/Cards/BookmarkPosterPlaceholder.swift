#if os(macOS)
import SwiftUI

struct BookmarkPosterPlaceholder: View {
    let title: String
    let url: String
    var siteName: String?

    private var domain: String {
        URL(string: url)?.host ?? ""
    }

    private var displaySiteName: String {
        let name = siteName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? (domain.isEmpty ? "Seahorse" : domain) : name
    }

    private var displayTitle: String {
        let value = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? displaySiteName : value
    }

    var body: some View {
        GeometryReader { geometry in
            let inset = max(12, geometry.size.width * 0.045)

            ZStack(alignment: .leading) {
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.25, blue: 0.27), Color(red: 0.26, green: 0.46, blue: 0.54)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                RadialGradient(
                    colors: [Color(red: 0.78, green: 0.84, blue: 0.55).opacity(0.65), .clear],
                    center: UnitPoint(x: 0.72, y: -0.15),
                    startRadius: 0,
                    endRadius: max(geometry.size.width, geometry.size.height) * 0.85
                )

                Image("BookmarkPlaceholderMark")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white.opacity(0.18))
                    .frame(width: geometry.size.width * 0.45, height: geometry.size.height * 0.84)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                    .padding(.trailing, geometry.size.width * 0.06)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    if geometry.size.height >= 130, displaySiteName != displayTitle {
                        Text(verbatim: displaySiteName)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                            .lineLimit(1)
                    }

                    Text(verbatim: displayTitle)
                        .font(.system(size: min(24, max(14, geometry.size.width * 0.045)), weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(geometry.size.height < 130 ? 2 : 3)
                        .multilineTextAlignment(.leading)
                }
                .frame(width: max(0, geometry.size.width * 0.62 - inset), alignment: .leading)
                .padding(.horizontal, inset)
                .padding(.bottom, domain.isEmpty ? 0 : 18)

                if !domain.isEmpty {
                    Text(verbatim: domain)
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                        .padding(inset)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: displayTitle))
    }
}
#endif
