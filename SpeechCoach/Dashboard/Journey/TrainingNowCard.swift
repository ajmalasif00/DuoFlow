import SwiftUI

struct TrainingNowCard: View {
    let pair: TrainingPair

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                SectionLabel("Training now · week \(pair.week) of \(pair.weeksTotal)")
                TrainingAspectCard(kind: .fix, aspect: pair.fix)
                TrainingAspectCard(kind: .grow, aspect: pair.grow)
            }
        }
    }
}

/// One training aspect. Opens its detail page.
struct TrainingAspectCard: View {
    let kind: FocusKind
    let aspect: TrainingAspect
    /// Shown on the Training page, e.g. "5 days left in this pair".
    var timeLeft: String?

    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        Button { navigation.open(.aspect(aspect.aspectID)) } label: {
            Card(padding: Theme.Space.m, radius: Theme.Radius.inner) {
                VStack(alignment: .leading, spacing: Theme.Space.cozy) {
                    HStack(spacing: Theme.Space.xs) {
                        FocusTag(kind: kind)
                        Text("\(aspect.area.name) · \(aspect.name)").font(Theme.Fonts.headline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HStack(spacing: Theme.Space.m) {
                        ScoreDelta(start: aspect.start, now: aspect.now)
                        Spacer(minLength: 0)
                        Sparkline(values: aspect.history)
                    }
                    Text(aspect.todayEvidence)
                        .font(Theme.Fonts.callout)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ProgressBar(value: aspect.mastery, caption: aspect.masteryCaption)
                    if let timeLeft {
                        Text(timeLeft).font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textTertiary)
                    }
                }
                .multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(CardButtonStyle())
        .accessibilityHint("Opens this aspect")
    }
}
