import SwiftUI

/// A real sentence: what you said → a better version → why.
struct QuoteBlock: View {
    let example: Example

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            Text("“\(example.said)”")
                .font(Theme.Fonts.quote)
                .foregroundStyle(Theme.Colors.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Space.snug) {
                Image(systemName: "arrow.right").font(Theme.Fonts.icon)
                    .accessibilityLabel("Better")
                Text(example.better).font(Theme.Fonts.headline)
            }
            .foregroundStyle(Theme.Colors.board)
            Text(example.why)
                .font(Theme.Fonts.callout)
                .foregroundStyle(Theme.Colors.textPrimary)
            Text("\(example.kind.name) · \(example.app) · \(example.time.formatted(date: .omitted, time: .shortened))")
                .font(Theme.Fonts.caption)
                .foregroundStyle(Theme.Colors.textTertiary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
        .accessibilityElement(children: .combine)
    }
}

/// Several quotes, divided by a hairline.
struct QuoteList: View {
    let examples: [Example]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            ForEach(Array(examples.enumerated()), id: \.element.id) { index, example in
                if index > 0 { Hairline() }
                QuoteBlock(example: example)
            }
        }
    }
}

#Preview("QuoteBlock") { PreviewPair { QuoteList(examples: MockDashboardSource.sampleExamples) } }
