import SwiftUI

/// The scrolling page every screen sits on: same padding, same maximum width.
struct ScreenScroll<Content: View>: View {
    var title: String?
    var purpose: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.l) {
                if let title {
                    VStack(alignment: .leading, spacing: Theme.Space.xxs) {
                        Text(title).font(Theme.Fonts.title).foregroundStyle(Theme.Colors.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        if let purpose {
                            Text(purpose).font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                content
            }
            .frame(maxWidth: 1040, alignment: .leading)
            .padding(.horizontal, Theme.Space.xxl)
            .padding(.vertical, Theme.Space.screenVertical)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.Colors.background)
    }
}
