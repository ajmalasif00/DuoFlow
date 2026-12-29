import SwiftUI

/// A small status capsule, used for upgrade missions and aspect states.
struct StateChip: View {
    /// `active` is filled like `complete`, but without the tick: still in progress.
    enum Style { case done, complete, active, pending }

    let text: String
    var style: Style = .done
    /// Set on a `rewardSurface` card, where grey text would be too faint.
    var onRewardCard = false

    var body: some View {
        HStack(spacing: Theme.Space.xxs) {
            if style == .done || style == .complete { Image(systemName: "checkmark").font(Theme.Fonts.iconSmall) }
            Text(text)
        }
        .font(Theme.Fonts.caption.weight(.medium))
        .foregroundStyle(foreground)
        .padding(.horizontal, Theme.Space.cozy)
        .padding(.vertical, Theme.Space.chip)
        .background { if style == .complete || style == .active { Capsule(style: .circular).fill(Theme.Colors.board) } }
        .overlay {
            switch style {
            case .done: Capsule(style: .circular).strokeBorder(Theme.Colors.board)
            case .pending: Capsule(style: .circular).strokeBorder(foreground, style: StrokeStyle(lineWidth: Theme.Stroke.thin, dash: Theme.Dash.outline))
            case .complete, .active: EmptyView()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var foreground: Color {
        switch style {
        case .complete, .active: Theme.Colors.onBoard
        case .done: Theme.Colors.board
        case .pending: onRewardCard ? Theme.Colors.onReward : Theme.Colors.textTertiary
        }
    }
}

#Preview("StateChip") {
    PreviewPair {
        StateChip(text: "Practised")
        StateChip(text: "Complete", style: .complete)
        StateChip(text: "Training", style: .active)
        StateChip(text: "Not used yet · bonus if you do", style: .pending)
    }
}
