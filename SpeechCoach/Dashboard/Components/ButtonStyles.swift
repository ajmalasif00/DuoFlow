import SwiftUI

/// Filled capsule: the main action.
struct PrimaryButtonStyle: ButtonStyle {
    /// On the green moment background the button turns cream.
    var onBoardSurface = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Fonts.headline)
            .foregroundStyle(onBoardSurface ? Theme.Colors.onRewardFill : Theme.Colors.onBoard)
            .padding(.horizontal, Theme.Space.l)
            .frame(minHeight: Theme.hitArea)
            .background(onBoardSurface ? Theme.Colors.reward : Theme.Colors.board, in: .capsule(style: .circular))
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
    }
}

/// Text only, with a full-size hit area.
struct QuietButtonStyle: ButtonStyle {
    var color: Color = Theme.Colors.board

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Fonts.callout.weight(.semibold))
            .foregroundStyle(color)
            .frame(minHeight: Theme.hitArea)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? Theme.Opacity.pressedQuiet : 1)
    }
}

/// For whole cards and rows that can be clicked.
struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(.rect)
            .opacity(configuration.isPressed ? Theme.Opacity.pressed : 1)
    }
}
