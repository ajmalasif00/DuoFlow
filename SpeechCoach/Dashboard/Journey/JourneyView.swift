import SwiftUI

/// Home: where am I, what am I training, and what is today's step.
struct JourneyView: View {
    let snapshot: DashboardSnapshot
    @Environment(DashboardStore.self) private var store

    var body: some View {
        ScreenScroll {
            if let week = store.weeklyMoment { WeekReadyBanner { store.present(week) } }
            JourneyHeader(snapshot: snapshot)
            JourneyStrip(stages: snapshot.stages)

            switch snapshot.state {
            case .gettingToKnowYou:
                GettingToKnowYouCard(progress: snapshot.diagnosis, isNew: snapshot.activeDays == 0)
                todaysStep
            case .morning:
                todaysStep
                whereAndTraining
            case .evening, .quietDay:
                whereAndTraining
                Text("Today on your journey").font(Theme.Fonts.title)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                todaysStep
                MomentsTodayCard(examples: snapshot.momentsToday, isQuiet: snapshot.state == .quietDay)
            }
            footer
        }
    }

    @ViewBuilder private var whereAndTraining: some View {
        if !snapshot.areas.isEmpty || snapshot.training != nil {
            TwoColumnRow {
                if !snapshot.areas.isEmpty { WhereYouAreCard(areas: snapshot.areas) }
                if let pair = snapshot.training { TrainingNowCard(pair: pair) }
            }
        }
    }

    @ViewBuilder private var todaysStep: some View {
        if snapshot.upgrade != nil || snapshot.wordOfDay != nil {
            TwoColumnRow {
                if let upgrade = snapshot.upgrade { UpgradeCard(upgrade: upgrade, state: snapshot.state) }
                if let word = snapshot.wordOfDay { WordOfDayCard(word: word, profession: snapshot.profession) }
            }
        }
    }

    private var footer: some View {
        var parts: [String] = []
        if snapshot.wordsToday > 0 { parts.append("\(snapshot.wordsToday.formatted()) words today") }
        if snapshot.streakDays > 0 { parts.append("\(snapshot.streakDays)-day streak") }
        if snapshot.upgrade != nil { parts.append("Tomorrow's upgrade arrives at 9 AM") }
        return Text(parts.joined(separator: " · "))
            .font(Theme.Fonts.caption)
            .foregroundStyle(Theme.Colors.textTertiary)
    }
}

#Preview("Journey, evening") { DashboardPreview(.evening) { JourneyView(snapshot: $0) } }
#Preview("Journey, morning") { DashboardPreview(.morning) { JourneyView(snapshot: $0) } }
#Preview("Journey, getting to know you") { DashboardPreview(.gettingToKnowYou) { JourneyView(snapshot: $0) } }
#Preview("Journey, quiet day") { DashboardPreview(.quietDay) { JourneyView(snapshot: $0) } }
#Preview("Journey, brand new") { DashboardPreview(.empty) { JourneyView(snapshot: $0) } }
