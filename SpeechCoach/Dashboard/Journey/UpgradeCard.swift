import SwiftUI

/// Today's mission: a sharper phrase from the user's own speech.
struct UpgradeCard: View {
    let upgrade: Upgrade
    let state: JourneyState

    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation
    @State private var showsExamples = false

    private var practised: Int { store.practised(upgrade) }
    private var isUsed: Bool { upgrade.usedToday > 0 }

    var body: some View {
        Card(style: .reward) {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                SectionLabel("Your upgrade today", color: Theme.Colors.onReward)
                VStack(alignment: .leading, spacing: Theme.Space.tight) {
                    Text("You often say (\(upgrade.timesSaid)× in \(upgrade.mainApp))").font(Theme.Fonts.caption)
                    Text("“\(upgrade.yourPhrase)”").font(Theme.Fonts.quote)
                }
                Button { navigation.open(.word(upgrade.id)) } label: {
                    VStack(alignment: .leading, spacing: Theme.Space.tight) {
                        Text("Try").font(Theme.Fonts.caption)
                        Text(upgrade.betterPhrase).font(Theme.Fonts.phrase).multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.hitArea, alignment: .leading)
                }
                .buttonStyle(CardButtonStyle())
                .accessibilityHint("Opens this phrase")

                if practised >= 3 || isUsed { result } else { practice }

                if state == .quietDay && !isUsed {
                    Text("This one carries over to tomorrow.").font(Theme.Fonts.callout)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var practice: some View {
        HStack(spacing: Theme.Space.m) {
            PracticeMic(id: "upgrade-\(upgrade.id)", phrase: upgrade.betterPhrase, title: "Say it 3 ways") {
                store.recordPractice(upgrade.id)
            }
            HStack(spacing: Theme.Space.snug) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .strokeBorder(Theme.Colors.onReward, lineWidth: Theme.Stroke.medium)
                        .background { if index < practised { Circle().fill(Theme.Colors.onReward) } }
                        .frame(width: 12, height: 12)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("\(practised) of 3 sentences practised")
        }
        Button(showsExamples ? "Hide examples" : "See examples") { showsExamples.toggle() }
            .buttonStyle(QuietButtonStyle(color: Theme.Colors.onReward))
        if showsExamples {
            VStack(alignment: .leading, spacing: Theme.Space.snug) {
                ForEach(upgrade.suggestions, id: \.self) { Text("“\($0)”").font(Theme.Fonts.quote) }
            }
        }
    }

    @ViewBuilder private var result: some View {
        HStack(spacing: Theme.Space.xs) {
            if practised >= 3 { StateChip(text: "Practised") }
            if isUsed {
                StateChip(text: "Used \(upgrade.usedToday)× today")
                StateChip(text: "Complete", style: .complete)
            } else {
                StateChip(text: "Now use it at work", style: .pending, onRewardCard: true)
            }
        }
        if let sentence = upgrade.usedSentence {
            VStack(alignment: .leading, spacing: Theme.Space.tight) {
                Text("You said").font(Theme.Fonts.caption)
                Text("“\(sentence)”").font(Theme.Fonts.quote)
            }
        }
    }
}
