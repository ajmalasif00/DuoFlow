import SwiftUI

struct JourneyHeader: View {
    let snapshot: DashboardSnapshot
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.xl) {
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                Text(greeting).font(Theme.Fonts.greeting).foregroundStyle(Theme.Colors.board)
                    .accessibilityAddTraits(.isHeader)
                if let headline = snapshot.headline {
                    Text(headline).font(Theme.Fonts.body).foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button { navigation.open(.trail) } label: { growth }
                .buttonStyle(CardButtonStyle())
                .accessibilityHint("Opens the Evolution trail")
        }
    }

    private var growth: some View {
        HStack(spacing: Theme.Space.s) {
            AnimalBadge(level: store.growth.current, look: store.growth.isAwake ? .awake : .resting)
            VStack(alignment: .leading, spacing: Theme.Space.snug) {
                Text(snapshot.journeyDay > 0 ? "Day \(snapshot.journeyDay) of your journey" : "Your journey starts here")
                    .font(Theme.Fonts.headline)
                    .foregroundStyle(Theme.Colors.textPrimary)
                ProgressBar(value: store.growth.progressToNext, caption: store.growth.nextCaption)
            }
            .frame(width: 180)
        }
    }

    private var greeting: String {
        let time = switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        default: "Good evening"
        }
        return snapshot.userName.isEmpty ? "\(time)." : "\(time), \(snapshot.userName)."
    }
}
