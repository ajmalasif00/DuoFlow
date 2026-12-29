import SwiftUI

extension View {
    /// The soft grey rounded panel used in the older windows (History, Recap).
    func panelBackground() -> some View {
        background(Color.secondary.opacity(Theme.Opacity.panel), in: RoundedRectangle(cornerRadius: Theme.Radius.panel))
    }
}

#Preview("Panel") {
    PreviewPair { Text("A grey panel").padding(Theme.Space.s).panelBackground() }
}
