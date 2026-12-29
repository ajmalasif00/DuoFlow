//
//  RecapView.swift
//  SpeechCoach — Phase 2b: shows the coach's latest feedback file.
//

import SwiftUI

struct RecapView: View {
    @Environment(AppState.self) private var appState

    private var reviewer: Reviewer { appState.reviewer }

    var body: some View {
        VStack(spacing: 0) {
            if let feedback = reviewer.latest {
                ScrollView {
                    RecapContent(feedback: feedback)
                        .padding(Theme.Space.xl)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                ContentUnavailableView(
                    "No Recap Yet",
                    systemImage: "text.book.closed",
                    description: Text("The coach reviews your day every evening. You can also run it now.")
                )
                .frame(maxHeight: .infinity)
            }
            Divider()
            ReviewBar()
                .padding(Theme.Space.s)
        }
        .frame(minWidth: 520, idealWidth: 600, minHeight: 480, idealHeight: 680)
    }
}

/// Status and the "Review Today Now" button.
struct ReviewBar: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack {
            switch appState.reviewer.status {
            case .idle:
                Text(nextReviewText).foregroundStyle(.secondary)
            case .running(let since):
                ProgressView().controlSize(.small)
                Text("Reviewing… started \(since.formatted(date: .omitted, time: .shortened)). This takes a few minutes.")
                    .foregroundStyle(.secondary)
            case .done(let at):
                Label("Reviewed at \(at.formatted(date: .omitted, time: .shortened))", systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            case .failed(let message):
                Label(message, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(Theme.Status.attention)
                    .lineLimit(2)
                    .textSelection(.enabled)
            }
            Spacer()
            Button("Review Today Now") {
                appState.reviewToday()
            }
            .disabled(appState.reviewer.isRunning)
        }
        .font(.callout)
    }

    private var nextReviewText: String {
        guard appState.reviewer.isEnabled else { return "Evening review is off (Settings)." }
        let m = appState.reviewer.reviewMinutes
        let time = Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: .now) ?? .now
        return "Next review: \(time.formatted(date: .omitted, time: .shortened))"
    }
}

private struct RecapContent: View {
    let feedback: Feedback

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.section) {
            // Header
            VStack(alignment: .leading, spacing: Theme.Space.xxs) {
                Text(dayTitle).font(.title2.bold())
                Text(stageLine).foregroundStyle(.secondary)
            }

            if let summary = feedback.summary, !summary.isEmpty {
                Text(summary).font(.title3)
            }

            if let progress = feedback.journey.diagnosis_progress, feedback.journey.stage == "diagnosis" {
                DiagnosisProgress(progress: progress)
            }

            if !feedback.focus_items.isEmpty {
                section("Today's focus") {
                    ForEach(feedback.focus_items) { IssueCard(issue: $0) }
                }
            }

            if let also = feedback.also_noticed {
                section("Also noticed") { IssueCard(issue: also) }
            }

            section("Win") {
                Label(feedback.win, systemImage: "star.fill")
                    .symbolRenderingMode(.multicolor)
            }

            section("Say this aloud tomorrow") {
                Text("“\(feedback.practice_line)”")
                    .font(.title3.italic())
                    .textSelection(.enabled)
            }

            MetricsRow(metrics: feedback.metrics)

            if !feedback.journey.skills.isEmpty {
                section("Your journey") {
                    ForEach(feedback.journey.skills) { SkillRow(skill: $0) }
                }
            }
        }
    }

    private var dayTitle: String {
        let date = try? Date(feedback.date, strategy: Date.ISO8601FormatStyle().year().month().day())
        return date?.formatted(date: .complete, time: .omitted) ?? feedback.date
    }

    private var stageLine: String {
        if feedback.journey.stage == "diagnosis" { return "Getting to know how you speak" }
        guard let skill = feedback.journey.active_skill_name else { return "Coaching" }
        let days = feedback.journey.days_on_active_skill.map { " · day \($0)" } ?? ""
        return "Working on: \(skill)\(days)"
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.xs) {
            Text(title).font(.headline)
            content()
        }
    }
}

private struct DiagnosisProgress: View {
    let progress: Feedback.Diagnosis

    var body: some View {
        let days = progress.days_with_dictation ?? 0, daysNeeded = max(progress.days_needed ?? 5, 1)
        let words = progress.words_total ?? 0, wordsNeeded = max(progress.words_needed ?? 1500, 1)
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            ProgressView(value: min(Double(days) / Double(daysNeeded), 1)) {
                Text("Day \(days) of \(daysNeeded)")
            }
            ProgressView(value: min(Double(words) / Double(wordsNeeded), 1)) {
                Text("\(words) of \(wordsNeeded) words")
            }
        }
        .font(.callout)
    }
}

private struct IssueCard: View {
    let issue: Feedback.Issue

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Space.snug) {
                Text(issue.said).strikethrough().foregroundStyle(.secondary)
                Image(systemName: "arrow.right").foregroundStyle(.tertiary)
                Text(issue.better).bold()
            }
            Text(issue.why).font(.callout).foregroundStyle(.secondary)
            if let app = issue.source_app {
                Text(issue.severity == "regional" ? "\(app) · regional, your choice" : app)
                    .font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(Theme.Space.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .panelBackground()
        .textSelection(.enabled)
    }
}

private struct MetricsRow: View {
    let metrics: Feedback.Metrics

    var body: some View {
        HStack(spacing: Theme.Space.xl) {
            stat("\(metrics.words_total)", "words")
            stat("\(metrics.dictations_total)", "dictations")
            stat(metrics.minutes_spoken.formatted(.number.precision(.fractionLength(1))), "minutes")
            stat(metrics.grammar_errors_per_100_words.formatted(.number.precision(.fractionLength(1))), "mistakes / 100 words")
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.tight) {
            Text(value).font(.title3.monospacedDigit().bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
}

private struct SkillRow: View {
    let skill: Feedback.Skill

    var body: some View {
        HStack {
            Image(systemName: symbol).foregroundStyle(color).frame(width: 18)
            Text(skill.name)
            Spacer()
            if let improved = skill.percent_improved {
                Text("\(Int(improved.rounded()))% better").font(.caption).foregroundStyle(.secondary)
            }
            Text(skill.state.capitalized).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var symbol: String {
        switch skill.state {
        case "mastered": "checkmark.circle.fill"
        case "active": "largecircle.fill.circle"
        case "refresh": "arrow.clockwise.circle"
        case "paused": "pause.circle"
        default: "circle"
        }
    }

    private var color: Color {
        switch skill.state {
        case "mastered": Theme.Status.good
        case "active": .accentColor
        case "refresh": Theme.Status.attention
        default: .secondary
        }
    }
}
