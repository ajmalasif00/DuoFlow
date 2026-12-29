import SwiftUI

/// "FIX" or "GROW".
struct FocusTag: View {
    let kind: FocusKind

    var body: some View {
        Text(kind.name.uppercased())
            .sectionLabelText()
            .foregroundStyle(kind == .fix ? Theme.Colors.onBoard : Theme.Colors.onRewardFill)
            .padding(.horizontal, Theme.Space.xs)
            .padding(.vertical, Theme.Space.tag)
            .background(kind == .fix ? Theme.Colors.board : Theme.Colors.reward, in: .capsule(style: .circular))
            .accessibilityLabel(kind.name)
    }
}

#Preview("FocusTag") { PreviewPair { FocusTag(kind: .fix); FocusTag(kind: .grow) } }
