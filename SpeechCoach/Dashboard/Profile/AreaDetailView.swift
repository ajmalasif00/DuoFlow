import SwiftUI

struct AreaDetailView: View {
    let area: Area
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        ScreenScroll(title: area.name, purpose: area.purpose) {
            if let score = store.areaScore(area) {
                ScoreDelta(start: score.start, now: score.now)
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.xs) {
                        SectionLabel("Aspects")
                        ForEach(score.aspects) { aspect in
                            AspectBar(aspect: aspect) { navigation.open(.aspect(aspect.id)) }
                        }
                    }
                }
                let examples = score.aspects.flatMap(\.examples).prefix(2)
                if !examples.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: Theme.Space.m) {
                            SectionLabel("In your own words")
                            QuoteList(examples: Array(examples))
                        }
                    }
                }
            } else {
                Card { EmptyState(title: "Nothing here yet.", detail: "This area fills in as you talk.") }
            }
        }
    }
}

/// One aspect as a bar from where it started to where it is now.
private struct AspectBar: View {
    let aspect: AspectScore
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                HStack(spacing: Theme.Space.s) {
                    Text(aspect.name).font(Theme.Fonts.headline)
                    StateChip(text: aspect.status.name, style: chipStyle)
                    Spacer(minLength: 0)
                    Text("\(aspect.start) → \(aspect.now)").font(Theme.Fonts.callout.monospacedDigit())
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                GeometryReader { geometry in
                    let unit = geometry.size.width / 100
                    ZStack(alignment: .leading) {
                        Capsule(style: .circular).fill(Theme.Colors.hairline)
                        Capsule(style: .circular).fill(Theme.Colors.board).frame(width: unit * CGFloat(aspect.now))
                        // Where it started.
                        Rectangle().fill(Theme.Colors.card).frame(width: 2).offset(x: unit * CGFloat(aspect.start))
                    }
                }
                .frame(height: 8)
            }
            .padding(.vertical, Theme.Space.xs)
        }
        .buttonStyle(CardButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(aspect.name), \(aspect.status.name). Started at \(aspect.start), now \(aspect.now)")
        .accessibilityAddTraits(.isButton)
    }

    private var chipStyle: StateChip.Style {
        switch aspect.status {
        case .training: .active
        case .strong, .achieved: .done
        case .comingUp: .pending
        }
    }
}

#Preview("Area detail") { DashboardPreview(.evening) { _ in AreaDetailView(area: .grammar) } }
