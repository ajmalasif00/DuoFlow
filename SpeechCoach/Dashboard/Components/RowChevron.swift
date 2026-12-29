import SwiftUI

/// The small arrow at the end of a row that opens a page.
struct RowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(Theme.Fonts.icon)
            .foregroundStyle(Theme.Colors.textTertiary)
    }
}

#Preview("RowChevron") { PreviewPair { RowChevron() } }
