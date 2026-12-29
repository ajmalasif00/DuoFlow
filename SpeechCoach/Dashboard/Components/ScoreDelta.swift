import SwiftUI

/// "52 → 68": where you started and where you are now.
struct ScoreDelta: View {
    let start: Int
    let now: Int

    var body: some View {
        HStack(spacing: Theme.Space.snug) {
            Text("\(start)").foregroundStyle(Theme.Colors.textTertiary)
            Text("→").foregroundStyle(Theme.Colors.textTertiary)
            Text("\(now)").foregroundStyle(Theme.Colors.board)
        }
        .font(Theme.Fonts.score)
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Started at \(start), now \(now)")
    }
}

#Preview("ScoreDelta") { PreviewPair { ScoreDelta(start: 52, now: 68) } }
