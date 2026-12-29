//
//  ComponentGallery.swift
//  SpeechCoach
//
//  Previews only: every shared component together, in light and dark mode.
//

import SwiftUI

/// Shows the same content in light mode (left) and dark mode (right).
struct PreviewPair<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            column.environment(\.colorScheme, .light)
            column.environment(\.colorScheme, .dark)
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) { content }
            .padding(Theme.Space.xl)
            .frame(width: 490, alignment: .leading)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Theme.Colors.background)
    }
}

struct ComponentGallery: View {
    var body: some View {
        PreviewPair {
            SectionLabel("Where you are")
            HStack {
                FocusTag(kind: .fix)
                FocusTag(kind: .grow)
                StateChip(text: "Practised")
                StateChip(text: "Complete", style: .complete)
                StateChip(text: "Not used yet", style: .pending)
            }
            JourneyStrip(stages: MockDashboardSource.sampleStages)
            HStack(spacing: Theme.Space.l) {
                ScoreDelta(start: 52, now: 68)
                Sparkline(values: MockDashboardSource.sampleAreas[0].history)
            }
            ProgressBar(value: 0.7, caption: "2 more good days to achieve")
            CardList(items: Array(MockDashboardSource.sampleAreas.prefix(2))) { area in
                HStack {
                    Text(area.area.name).font(Theme.Fonts.headline)
                    Spacer()
                    RowChevron()
                }
                .padding(.horizontal, Theme.Space.l)
                .frame(minHeight: 52)
            }
            Text("A grey panel").padding(Theme.Space.s).panelBackground()
            Card { QuoteBlock(example: MockDashboardSource.sampleExamples[0]) }
            Card(style: .reward) {
                VStack(alignment: .leading, spacing: Theme.Space.s) {
                    Text("stepping out for an errand").font(Theme.Fonts.phrase)
                    StateChip(text: "Not used yet", style: .pending, onRewardCard: true)
                    Button {} label: { PracticeMicLabel(state: .idle, title: "Say it 3 ways") }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
            HStack(spacing: Theme.Space.m) {
                AnimalBadge(level: .number(8), size: 32)
                AnimalBadge(level: .number(8))
                AnimalBadge(level: .number(8), look: .resting)
                AnimalBadge(level: .number(9), look: .locked)
            }
            EmptyState(title: "No talking today, see you tomorrow.", detail: "Your animal is happy to rest.")
            SpiderChart(areas: MockDashboardSource.sampleAreas, training: [.grammar: .fix, .politeness: .grow])
                .frame(height: 300)
        }
        .fixedSize()
    }
}

#Preview("All components") { ScrollView { ComponentGallery() }.frame(width: 1000, height: 900) }
