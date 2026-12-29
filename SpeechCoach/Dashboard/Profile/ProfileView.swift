import SwiftUI

struct ProfileView: View {
    let snapshot: DashboardSnapshot
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        ScreenScroll(title: "Profile", purpose: "Your English across 8 areas: where you stand and how far you've come.") {
            if snapshot.areas.isEmpty {
                Card { EmptyState(title: "Your profile is on its way.",
                                  detail: "Keep talking as you normally do, and it will take shape here.") }
            } else {
                header
                Card {
                    SpiderChart(areas: snapshot.areas, training: store.trainingAreas) { navigation.open(.area($0)) }
                        .frame(maxWidth: 560)
                        .frame(height: 440)
                        .frame(maxWidth: .infinity)
                }
                strengths
                allAreas
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Theme.Space.xxs) {
            Text(levelLabel).font(Theme.Fonts.phrase).foregroundStyle(Theme.Colors.board)
            if let first = snapshot.activeDayDates.first {
                Text("Measured since \(first.formatted(.dateTime.day().month()))")
                    .font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textTertiary)
            }
        }
    }

    private var levelLabel: String {
        let average = snapshot.areas.map(\.now).reduce(0, +) / max(snapshot.areas.count, 1)
        return switch average {
        case ..<45: "Finding your voice, one day at a time"
        case ..<60: "Growing speaker, getting more confident"
        case ..<78: "Confident speaker, growing into polished"
        default: "Polished speaker"
        }
    }

    private var strengths: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            SectionLabel("Your strengths")
            HStack(spacing: Theme.Space.l) {
                ForEach(snapshot.areas.sorted { $0.now > $1.now }.prefix(3)) { score in
                    Card(padding: Theme.Space.m) {
                        VStack(alignment: .leading, spacing: Theme.Space.xxs) {
                            Text("\(score.area.name) \(score.now)").font(Theme.Fonts.headline)
                                .foregroundStyle(Theme.Colors.board)
                            Text(score.area.strength.prefix(1).uppercased() + score.area.strength.dropFirst())
                                .font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
                        }
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var allAreas: some View {
        let training = store.trainingAreas
        // Training areas first; the rest keep their usual order.
        let sorted = snapshot.areas.filter { training[$0.area] != nil } + snapshot.areas.filter { training[$0.area] == nil }
        return VStack(alignment: .leading, spacing: Theme.Space.s) {
            SectionLabel("All areas")
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(sorted) { score in
                        AreaRow(score: score, training: training[score.area]) { navigation.open(.area(score.area)) }
                        Hairline()
                    }
                    HStack {
                        Text("Pronunciation")
                        Spacer()
                        Text("Coming later").font(Theme.Fonts.caption)
                    }
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.textTertiary)
                    .padding(.horizontal, Theme.Space.l)
                    .frame(minHeight: 52)
                }
            }
        }
    }
}

private struct AreaRow: View {
    let score: AreaScore
    let training: FocusKind?
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: Theme.Space.m) {
                Text(score.area.name).font(Theme.Fonts.headline)
                if let training { FocusTag(kind: training) }
                Spacer(minLength: 0)
                Sparkline(values: score.history)
                Text("\(score.now)").font(Theme.Fonts.headline.monospacedDigit())
                    .foregroundStyle(Theme.Colors.board)
                    .frame(width: 32, alignment: .trailing)
                Text(change).font(Theme.Fonts.callout.monospacedDigit())
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .frame(width: 36, alignment: .trailing)
                RowChevron()
            }
            .padding(.horizontal, Theme.Space.l)
            .frame(minHeight: 52)
        }
        .buttonStyle(CardButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(score.area.name), \(score.now), \(change) since you started")
        .accessibilityAddTraits(.isButton)
    }

    private var change: String {
        let difference = score.now - score.start
        return difference > 0 ? "+\(difference)" : "\(difference)"
    }
}

#Preview("Profile") { DashboardPreview(.evening) { ProfileView(snapshot: $0) } }
#Preview("Profile, first week") { DashboardPreview(.gettingToKnowYou) { ProfileView(snapshot: $0) } }
