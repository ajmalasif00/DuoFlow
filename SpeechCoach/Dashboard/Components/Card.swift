import SwiftUI

/// The standard card. `.reward` is the warm, full-colour one for the upgrade.
struct Card<Content: View>: View {
    enum Style { case standard, reward }

    var style: Style = .standard
    var padding: CGFloat = Theme.Space.l
    var radius: CGFloat = Theme.Radius.card
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .foregroundStyle(style == .reward ? Theme.Colors.onReward : Theme.Colors.textPrimary)
            .background(style == .reward ? Theme.Colors.rewardSurface : Theme.Colors.card,
                        in: RoundedRectangle(cornerRadius: radius))
            .overlay {
                if style == .standard {
                    RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.Colors.hairline)
                }
            }
    }
}

#Preview("Card") {
    PreviewPair {
        Card { Text("A standard card").font(Theme.Fonts.body) }
        Card(style: .reward) { Text("A reward card").font(Theme.Fonts.phrase) }
    }
}
