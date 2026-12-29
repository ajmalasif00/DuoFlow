import SwiftUI

/// Before the profile exists: how far along we are, and one light observation.
struct GettingToKnowYouCard: View {
    let progress: DiagnosisStatus?
    let isNew: Bool

    var body: some View {
        Card(padding: Theme.Space.xl) {
            HStack(alignment: .center, spacing: Theme.Space.xxl) {
                ring
                VStack(alignment: .leading, spacing: Theme.Space.xs) {
                    SectionLabel("Getting to know you")
                    Text(title).font(Theme.Fonts.phrase)
                    Text(detail).font(Theme.Fonts.body).foregroundStyle(Theme.Colors.textSecondary)
                    if let observation = progress?.observation {
                        Text(observation).font(Theme.Fonts.quote).foregroundStyle(Theme.Colors.board)
                            .padding(.top, Theme.Space.xs)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var day: Int { min(progress?.day ?? 0, needed) }
    private var needed: Int { max(progress?.daysNeeded ?? 5, 1) }
    private var words: Int { progress?.words ?? 0 }
    private var wordsNeeded: Int { max(progress?.wordsNeeded ?? 1500, 1) }
    private var isReady: Bool { day >= needed && words >= wordsNeeded }

    private var title: String {
        if isNew { return "Hold the talk key and speak." }
        if isReady { return "Your profile is almost ready." }
        return "Keep talking as you normally do."
    }

    private var detail: String {
        let count = "\(min(words, wordsNeeded).formatted()) of \(wordsNeeded.formatted()) words"
        return isNew ? "Your profile takes shape after \(needed) days of talking. \(count)." : count
    }

    private var ring: some View {
        // The ring follows whichever is further behind, so it never looks finished too early.
        let value = min(Double(day) / Double(needed), Double(words) / Double(wordsNeeded), 1)
        return ZStack {
            Circle().stroke(Theme.Colors.hairline, lineWidth: Theme.Stroke.ring)
            Circle().trim(from: 0, to: value)
                .stroke(Theme.Colors.board, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: Theme.Space.tight) {
                Text("Day \(day)").font(Theme.Fonts.score).foregroundStyle(Theme.Colors.board)
                Text("of \(needed)").font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .frame(width: 132, height: 132)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Day \(day) of \(needed)")
    }
}
