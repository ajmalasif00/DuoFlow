import SwiftUI

/// A friendly sentence for when there is nothing to show yet.
struct EmptyState: View {
    let title: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            Text(title)
                .font(Theme.Fonts.phrase)
                .foregroundStyle(Theme.Colors.textPrimary)
            if let detail {
                Text(detail)
                    .font(Theme.Fonts.callout)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview("EmptyState") { PreviewPair { EmptyState(title: "No talking today, see you tomorrow.", detail: "Your animal is happy to rest.") } }
