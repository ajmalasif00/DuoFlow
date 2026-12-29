import SwiftUI

/// The 18 animals across 6 worlds, as one path that scrolls sideways.
struct EvolutionTrailView: View {
    @Environment(DashboardStore.self) private var store

    private let step: CGFloat = 200
    private let height: CGFloat = 480

    var body: some View {
        let growth = store.growth
        VStack(alignment: .leading, spacing: Theme.Space.l) {
            VStack(alignment: .leading, spacing: Theme.Space.xxs) {
                Text("Evolution trail").font(Theme.Fonts.title).foregroundStyle(Theme.Colors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("Your animal grows with every day you talk. It never shrinks; when you're away, it rests.")
                    .font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
            }
            .padding(.horizontal, Theme.Space.xxl)

            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    ZStack(alignment: .topLeading) {
                        worlds
                        path
                        HStack(spacing: 0) {
                            ForEach(GrowthLevel.all) { level in
                                TrailStop(level: level, growth: growth, passedOn: passedLine(level))
                                    .offset(y: rise(level.level))
                                    .frame(width: step, height: height)
                                    .id("level-\(level.level)")
                            }
                        }
                    }
                    .frame(height: height)
                }
                .onAppear { proxy.scrollTo("level-\(growth.current.level)", anchor: .center) }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Space.screenVertical)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.Colors.background)
        .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
    }

    private func rise(_ level: Int) -> CGFloat { sin(CGFloat(level) * 1.1) * 40 }

    private var worlds: some View {
        HStack(spacing: 0) {
            ForEach(GrowthLevel.worlds.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: Theme.Space.tight) {
                    Text(GrowthLevel.worlds[index].name).font(Theme.Fonts.phrase)
                    Text(GrowthLevel.worlds[index].motion).font(Theme.Fonts.callout)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                .foregroundStyle(Theme.Colors.textPrimary)
                .padding(Theme.Space.l)
                .frame(width: step * 3, height: height, alignment: .topLeading)
                .background(tint(index))
            }
        }
    }

    /// Alternates cream and green, a little stronger in each later world.
    private func tint(_ world: Int) -> Color {
        // Any stronger and the text on top drops below 4.5:1 in dark mode.
        world.isMultiple(of: 2)
            ? Theme.Colors.board.opacity(0.08 + Double(world) * 0.02)
            : Theme.Colors.reward.opacity(0.12 + Double(world) * 0.016)
    }

    private var path: some View {
        Path { path in
            for level in GrowthLevel.all {
                let point = CGPoint(x: (CGFloat(level.level) - 0.5) * step, y: height / 2 + rise(level.level))
                if level.level == 1 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        .stroke(Theme.Colors.textTertiary.opacity(Theme.Opacity.line), style: StrokeStyle(lineWidth: Theme.Stroke.regular, lineCap: .round, dash: Theme.Dash.path))
        .accessibilityHidden(true)
    }

    /// "3 Dec · 1 aspect achieved"
    private func passedLine(_ level: GrowthLevel) -> String? {
        let days = store.snapshot?.activeDayDates ?? []
        let index = max(level.activeDays - 1, 0)
        guard days.indices.contains(index) else { return nil }
        let date = days[index]
        let achieved = (store.snapshot?.achieved ?? []).filter { $0.date <= date }.count
        let when = date.formatted(.dateTime.day().month())
        switch achieved {
        case 0: return when
        case 1: return "\(when)\nFirst aspect achieved"
        default: return "\(when)\n\(achieved) aspects achieved"
        }
    }
}

private struct TrailStop: View {
    let level: GrowthLevel
    let growth: Growth
    let passedOn: String?

    private var isCurrent: Bool { level == growth.current }
    private var isNext: Bool { level == growth.next }
    private var isPassed: Bool { level.level < growth.current.level }

    var body: some View {
        // The badge sits on the path; the text hangs below without moving it.
        badge.overlay(alignment: .bottom) {
            caption.fixedSize(horizontal: false, vertical: true).frame(width: 170)
                .alignmentGuide(.bottom) { $0[.top] - 10 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    @ViewBuilder private var badge: some View {
        if isCurrent {
            AnimalBadge(level: level, look: growth.isAwake ? .awake : .resting, size: 160)
                .padding(Theme.Space.snug)
                .overlay { Circle().strokeBorder(Theme.Colors.reward, lineWidth: Theme.Stroke.heavy) }
        } else if isNext {
            Circle().fill(Theme.Colors.background)
                .overlay { Circle().strokeBorder(Theme.Colors.board, style: StrokeStyle(lineWidth: Theme.Stroke.regular, dash: Theme.Dash.upcoming)) }
                .overlay { Image(systemName: "pawprint").font(Theme.Fonts.trailSymbol).foregroundStyle(Theme.Colors.board) }
                .frame(width: 88, height: 88)
        } else {
            AnimalBadge(level: level, look: isPassed ? .awake : .locked, size: 80)
                .overlay { if isPassed { Circle().strokeBorder(Theme.Colors.reward.opacity(Theme.Opacity.muted)) } }
        }
    }

    @ViewBuilder private var caption: some View {
        VStack(spacing: Theme.Space.tight) {
            if isCurrent {
                Text("You are here").font(Theme.Fonts.headline).foregroundStyle(Theme.Colors.board)
            } else if isNext {
                Text(level.animal).font(Theme.Fonts.headline)
                Text(needs).font(Theme.Fonts.caption)
            } else if isPassed {
                Text(level.animal).font(Theme.Fonts.headline)
                if let passedOn { Text(passedOn).font(Theme.Fonts.caption) }
            }
        }
        .foregroundStyle(Theme.Colors.textPrimary)
        .multilineTextAlignment(.center)
    }

    /// What the next animal takes, without repeating its name.
    private var needs: String {
        let days = growth.daysToNext
        return days > 0 ? "\(days) more active \(days == 1 ? "day" : "days")" : "Achieve \(level.aspectsNeeded) aspects"
    }

    private var spoken: String {
        if isCurrent { return "You are here: \(level.animal), level \(level.level)" }
        if isNext { return "Next: \(level.animal). \(growth.nextCaption)" }
        return isPassed ? "\(level.animal), level \(level.level). \(passedOn ?? "")" : "A later animal"
    }
}

#Preview("Evolution trail") { DashboardPreview(.evening) { _ in EvolutionTrailView() } }
