import SwiftUI

/// A thin bar with an optional caption below.
struct ProgressBar: View {
    let value: Double
    var caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            GeometryReader { geometry in
                Capsule(style: .circular).fill(Theme.Colors.hairline)
                    .overlay(alignment: .leading) {
                        Capsule(style: .circular).fill(Theme.Colors.board)
                            .frame(width: geometry.size.width * min(max(value, 0), 1))
                    }
            }
            .frame(height: 6)
            if let caption {
                Text(caption)
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption ?? "Progress")
        .accessibilityValue("\(Int(min(max(value, 0), 1) * 100)) percent")
    }
}

#Preview("ProgressBar") { PreviewPair { ProgressBar(value: 0.7, caption: "2 more good days to achieve") } }
