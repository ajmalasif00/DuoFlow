import SwiftUI

struct WeekReadyBanner: View {
    let open: () -> Void

    var body: some View {
        HStack {
            Text("Your week is ready").font(Theme.Fonts.headline)
            Spacer()
            Button("Open", action: open)
                .buttonStyle(QuietButtonStyle(color: Theme.Colors.onBoard))
        }
        .foregroundStyle(Theme.Colors.onBoard)
        .padding(.horizontal, Theme.Space.l)
        .background(Theme.Colors.board, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }
}
