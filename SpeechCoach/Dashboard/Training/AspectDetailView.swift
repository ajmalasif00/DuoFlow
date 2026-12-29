import Charts
import SwiftUI

struct AspectDetailView: View {
    let id: String
    @Environment(DashboardStore.self) private var store

    var body: some View {
        let found = store.aspect(id)
        let training = store.trainingAspect(id)
        let guide = AspectGuide.guide(id)

        ScreenScroll(title: guide?.name ?? found?.score.name ?? "This aspect", purpose: guide?.what) {
            if let found {
                HStack(spacing: Theme.Space.s) {
                    if let training { FocusTag(kind: training.kind) } else { StateChip(text: found.score.status.name) }
                    Text(found.area.name).font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
                    Spacer(minLength: 0)
                    ScoreDelta(start: found.score.start, now: found.score.now)
                }
            }
            if let guide {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.xs) {
                        SectionLabel("The simple rule")
                        Text(guide.rule).font(Theme.Fonts.phrase).foregroundStyle(Theme.Colors.board)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if let examples = found?.score.examples.prefix(4), !examples.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.m) {
                        SectionLabel("In your own words")
                        QuoteList(examples: Array(examples))
                    }
                }
            }
            if let lines = guide?.lines, !lines.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.m) {
                        SectionLabel("Say these aloud")
                        ForEach(lines) { line in
                            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                                Text("“\(line.text)”").font(Theme.Fonts.quote)
                                    .fixedSize(horizontal: false, vertical: true)
                                PracticeMic(id: line.id, phrase: line.key)
                            }
                        }
                    }
                }
            }
            if let history = training?.aspect.history, history.count > 1, let start = found?.score.start {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.s) {
                        SectionLabel("The last \(history.count) days")
                        ScoreChart(history: history, start: start)
                    }
                }
            }
        }
    }
}

/// The score over time, with a dashed line where it started.
private struct ScoreChart: View {
    let history: [Int]
    let start: Int

    var body: some View {
        let low = max((history + [start]).min()! - 6, 0)
        let high = min((history + [start]).max()! + 6, 100)
        Chart {
            RuleMark(y: .value("Started", start))
                .foregroundStyle(Theme.Colors.started)
                .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.medium, dash: Theme.Dash.outline))
                .annotation(position: .bottom, alignment: .leading) {
                    Text("When you started").font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textTertiary)
                }
            ForEach(Array(history.enumerated()), id: \.offset) { day, value in
                LineMark(x: .value("Day", day - history.count + 1), y: .value("Score", value))
                    .interpolationMethod(.monotone)
                    .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.regular, lineCap: .round))
                    .foregroundStyle(Theme.Colors.board)
            }
        }
        .chartYScale(domain: low...high)
        .chartXAxis {
            AxisMarks(values: [1 - history.count, 0]) { value in
                AxisValueLabel(anchor: value.index == 0 ? .topLeading : .topTrailing) {
                    Text(value.index == 0 ? "\(history.count - 1) days ago" : "Today")
                        .font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textTertiary)
                }
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic(desiredCount: 3)) {
                AxisGridLine().foregroundStyle(Theme.Colors.hairline)
                AxisValueLabel().font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textTertiary)
            }
        }
        .frame(height: 180)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Started at \(start), now \(history.last ?? start)")
    }
}

#Preview("Aspect detail") { DashboardPreview(.evening) { _ in AspectDetailView(id: "articles") } }
