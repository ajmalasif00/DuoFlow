import SwiftUI

struct WelcomeContent: View {
    @Binding var profession: String
    let onSubmit: () -> Void

    private let suggestions = ["Designer", "Engineer", "Product manager", "Marketer", "Consultant"]

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            VStack(spacing: Theme.Space.s) {
                Text("What do you do?").font(Theme.Fonts.phrase)
                TextField("What do you do?", text: $profession, prompt: Text("Your work").foregroundStyle(Theme.Colors.reward.opacity(Theme.Opacity.supporting)))
                    .textFieldStyle(.plain)
                    .font(Theme.Fonts.title)
                    .multilineTextAlignment(.center)
                    .onSubmit(onSubmit)
                    .padding(.horizontal, Theme.Space.m)
                    .frame(width: 320, height: Theme.hitArea)
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.inner).strokeBorder(Theme.Colors.reward) }
                HStack(spacing: Theme.Space.xs) {
                    ForEach(suggestions, id: \.self) { suggestion in
                        let isChosen = profession == suggestion
                        Button { profession = suggestion } label: {
                            Text(suggestion)
                                .font(Theme.Fonts.callout)
                                .foregroundStyle(isChosen ? Theme.Colors.onRewardFill : Theme.Colors.reward)
                                .padding(.horizontal, Theme.Space.s)
                                .padding(.vertical, Theme.Space.snug)
                                .background { if isChosen { Capsule(style: .circular).fill(Theme.Colors.reward) } }
                                .overlay { Capsule(style: .circular).strokeBorder(Theme.Colors.reward) }
                                .frame(minHeight: Theme.hitArea)
                        }
                        .buttonStyle(CardButtonStyle())
                        .accessibilityAddTraits(isChosen ? .isSelected : [])
                    }
                }
            }
            Text("Dictation and polish stay on this Mac. The evening review sends that day's text to Anthropic through Claude Code. You can turn it off in Settings.")
                .font(Theme.Fonts.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
