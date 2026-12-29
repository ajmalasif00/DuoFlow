import SwiftUI

/// The stages of the journey, joined by short dashes.
struct JourneyStrip: View {
    let stages: [JourneyStage]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Space.xs) {
                ForEach(Array(stages.enumerated()), id: \.element.id) { index, stage in
                    if index > 0 {
                        Rectangle().fill(Theme.Colors.textTertiary).frame(width: 12, height: Theme.Stroke.thin)
                            .accessibilityHidden(true)
                    }
                    chip(stage)
                }
            }
            .padding(Theme.Space.edge)
        }
        .scrollIndicators(.never)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
    }

    private func chip(_ stage: JourneyStage) -> some View {
        HStack(spacing: Theme.Space.chip) {
            if stage.status == .done { Image(systemName: "checkmark").font(Theme.Fonts.iconSmall) }
            Text(title(stage))
        }
        .font(Theme.Fonts.callout.weight(stage.status == .now ? .semibold : .regular))
        .foregroundStyle(color(stage.status))
        .padding(.horizontal, Theme.Space.s)
        .padding(.vertical, Theme.Space.snug)
        .background { if stage.status == .now { Capsule(style: .circular).fill(Theme.Colors.board) } }
        .overlay {
            switch stage.status {
            case .done: Capsule(style: .circular).strokeBorder(Theme.Colors.board)
            case .next: Capsule(style: .circular).strokeBorder(Theme.Colors.textTertiary, style: StrokeStyle(lineWidth: Theme.Stroke.thin, dash: Theme.Dash.outline))
            case .now: EmptyView()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(stage.status == .done ? "Done: \(stage.title)" : title(stage))
    }

    private func title(_ stage: JourneyStage) -> String {
        switch stage.status {
        case .done: stage.title
        case .now: "Now · \(stage.title)"
        case .next: "Next · \(stage.title)"
        }
    }

    private func color(_ status: JourneyStage.Status) -> Color {
        switch status {
        case .done: Theme.Colors.board
        case .now: Theme.Colors.onBoard
        case .next: Theme.Colors.textSecondary
        }
    }
}

#Preview("JourneyStrip") { PreviewPair { JourneyStrip(stages: MockDashboardSource.sampleStages) } }
