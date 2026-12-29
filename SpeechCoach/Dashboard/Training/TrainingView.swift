import SwiftUI

struct TrainingView: View {
    let snapshot: DashboardSnapshot
    @Environment(DashboardStore.self) private var store

    var body: some View {
        ScreenScroll(title: "Training", purpose: "What you're working on, what's next and what you've achieved.") {
            if snapshot.training == nil && store.comingUp.isEmpty && snapshot.achieved.isEmpty {
                Card { EmptyState(title: "Your training plan is on its way.",
                                  detail: "Keep talking as you normally do, and your first two aspects will appear here.") }
            }
            if let pair = snapshot.training {
                SectionLabel("Training now · week \(pair.week) of \(pair.weeksTotal)")
                TwoColumnRow {
                    TrainingAspectCard(kind: .fix, aspect: pair.fix, timeLeft: timeLeft(pair))
                    TrainingAspectCard(kind: .grow, aspect: pair.grow, timeLeft: timeLeft(pair))
                }
            }
            if !store.comingUp.isEmpty {
                SectionLabel("Coming up")
                CardList(items: Array(store.comingUp.prefix(4))) { aspect in
                    ComingUpRow(aspect: aspect)
                }
            }
            if !snapshot.achieved.isEmpty {
                SectionLabel("Achieved")
                CardList(items: snapshot.achieved) { aspect in
                    AchievedRow(aspect: aspect)
                }
            }
        }
    }

    /// Pairs run in whole weeks, so this stays a simple count.
    private func timeLeft(_ pair: TrainingPair) -> String {
        let weeks = pair.weeksTotal - pair.week
        return weeks <= 0 ? "Last week of this pair" : "\(weeks) more \(weeks == 1 ? "week" : "weeks") after this one"
    }
}

private struct ComingUpRow: View {
    let aspect: PlannedAspect
    @Environment(DashboardStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            FocusTag(kind: aspect.kind)
            VStack(alignment: .leading, spacing: Theme.Space.tight) {
                Text(aspect.name).font(Theme.Fonts.headline)
                Text(aspect.reason).font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
            }
            Spacer(minLength: Theme.Space.s)
            if store.isInNextPair(aspect) {
                StateChip(text: "In your next pair")
            } else {
                Button("Swap into next pair") {
                    withAnimation(Theme.Motion.change(reduceMotion: reduceMotion)) { store.swapIntoNextPair(aspect) }
                }
                .buttonStyle(QuietButtonStyle())
                .accessibilityLabel("Swap \(aspect.name) into next pair")
            }
        }
        .padding(.horizontal, Theme.Space.l)
        .padding(.vertical, Theme.Space.xs)
        .frame(minHeight: 60)
    }
}

private struct AchievedRow: View {
    let aspect: AchievedAspect
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        Button { navigation.open(.aspect(aspect.id)) } label: {
            HStack(spacing: Theme.Space.s) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.Colors.board)
                Text("\(aspect.name) · \(aspect.beforeAfter)").font(Theme.Fonts.body)
                if aspect.needsRefresh { StateChip(text: "Refresh", style: .pending) }
                Spacer(minLength: 0)
                Text(aspect.date.formatted(.dateTime.day().month())).font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textTertiary)
            }
            .padding(.horizontal, Theme.Space.l)
            .frame(minHeight: 52)
        }
        .buttonStyle(CardButtonStyle())
    }
}

#Preview("Training") { DashboardPreview(.evening) { TrainingView(snapshot: $0) } }
#Preview("Training, first week") { DashboardPreview(.gettingToKnowYou) { TrainingView(snapshot: $0) } }
