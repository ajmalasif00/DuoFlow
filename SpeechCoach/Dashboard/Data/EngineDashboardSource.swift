//
//  EngineDashboardSource.swift
//  SpeechCoach
//
//  Real data: counts from the saved dictations, plus the coach's
//  progress/journey.json and newest feedback file. Read only.
//
//  Not written by the coach yet, so their blocks stay hidden: headline, areas,
//  training, comingUp, achieved, upgrade, vocabulary, weekReady, pendingMoments.
//

import Foundation

struct EngineDashboardSource: DashboardSource {
    var profession: String?
    // Replaceable, so this can be tested on sample files.
    var database = DataFolder.url.appending(path: "speechcoach.sqlite")
    var engineFolder = Reviewer.engineURL
    var now = Date.now

    func load() async -> DashboardSnapshot {
        let calendar = Calendar.current
        let spoken = DictationReader.all(in: database)
        let today = spoken.filter { calendar.isDate($0.date, inSameDayAs: now) }
        let days = Array(Set(spoken.map { calendar.startOfDay(for: $0.date) })).sorted()

        let journey = readJourney()
        let feedback = readNewestFeedback()
        // Either file may be the more recent one; once coaching starts it stays started.
        let isCoaching = journey?.stage == "coaching" || feedback?.journey.stage == "coaching"
        let state = currentState(isCoaching: isCoaching, feedbackDay: feedback?.date, spokeToday: !today.isEmpty)

        let profession = self.profession ?? "Designer"
        var word = WordList.word(for: profession, on: now)
        if let target = word?.word { word?.usedIn = today.last { Self.says(target, in: $0.text) }?.app }

        return DashboardSnapshot(
            userName: Self.firstName,
            profession: profession,
            journeyDay: dayCount(from: days.first),
            activeDays: days.count,
            streakDays: streak(days),
            lastActiveDate: days.last,
            state: state,
            weekReady: false,
            headline: nil,
            diagnosis: isCoaching ? nil : diagnosis(journey, feedback, spoken: spoken, activeDays: days.count),
            stages: stages(isCoaching: isCoaching, skills: feedback?.journey.skills ?? []),
            areas: [],
            training: nil,
            comingUp: [],
            achieved: [],
            upgrade: nil,
            wordOfDay: word,
            momentsToday: state == .evening ? examples(feedback, spoken: spoken) : [],
            vocabulary: [],
            wordsToday: today.reduce(0) { $0 + $1.wordCount },
            pendingMoments: [],
            activeDayDates: days
        )
    }

    // MARK: The coach's files

    private struct JourneyFile: Decodable {
        struct Diagnosis: Decodable { let days_with_dictation: Int?; let words_total: Int? }
        let stage: String
        let diagnosis: Diagnosis?
    }

    private func readJourney() -> JourneyFile? {
        let url = engineFolder.appending(path: "progress/journey.json")
        guard let data = try? Data(contentsOf: url) else {
            print("[Dashboard] No journey file yet.")
            return nil
        }
        do { return try JSONDecoder().decode(JourneyFile.self, from: data) }
        catch {
            print("[Dashboard] The journey file could not be read: \(error)")
            return nil
        }
    }

    /// The newest feedback file that can be read. A damaged one is skipped.
    private func readNewestFeedback() -> Feedback? {
        let folder = engineFolder.appending(path: "feedback")
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
            .lazy.compactMap { Reviewer.loadFeedback($0) }.first
    }

    // MARK: Working things out

    private func currentState(isCoaching: Bool, feedbackDay: String?, spokeToday: Bool) -> JourneyState {
        guard isCoaching else { return .gettingToKnowYou }
        if feedbackDay == Reviewer.dayString(now) { return .evening }
        let reviewMinutes = UserDefaults.standard.object(forKey: Reviewer.Key.minutes) as? Int ?? 21 * 60
        let clock = Calendar.current.dateComponents([.hour, .minute], from: now)
        let isEvening = (clock.hour ?? 0) * 60 + (clock.minute ?? 0) >= reviewMinutes
        return isEvening && !spokeToday ? .quietDay : .morning
    }

    /// The coach's own count can lag behind (it counts reviewed days), so show
    /// whichever is further along.
    private func diagnosis(_ journey: JourneyFile?, _ feedback: Feedback?, spoken: [SpokenEntry], activeDays: Int) -> DiagnosisStatus {
        let reviewed = feedback?.journey.diagnosis_progress
        let words = spoken.reduce(0) { $0 + $1.wordCount }
        return DiagnosisStatus(
            day: max(activeDays, journey?.diagnosis?.days_with_dictation ?? 0, reviewed?.days_with_dictation ?? 0),
            daysNeeded: reviewed?.days_needed ?? 5,
            words: max(words, journey?.diagnosis?.words_total ?? 0, reviewed?.words_total ?? 0),
            wordsNeeded: reviewed?.words_needed ?? 1500,
            observation: feedback?.summary
        )
    }

    private func stages(isCoaching: Bool, skills: [Feedback.Skill]) -> [JourneyStage] {
        guard isCoaching else { return Self.firstStages }
        var stages = [JourneyStage(id: "diagnosis", title: "Getting to know you", status: .done),
                      JourneyStage(id: "profile", title: "Your profile", status: .done)]
        func add(_ states: [String], as status: JourneyStage.Status) {
            stages += skills.filter { states.contains($0.state) }
                .map { JourneyStage(id: $0.skill_id, title: $0.name, status: status) }
        }
        add(["mastered"], as: .done)
        add(["active", "refresh"], as: .now)
        add(["next"], as: .next)
        return stages
    }

    static let firstStages = [
        JourneyStage(id: "diagnosis", title: "Getting to know you", status: .now),
        JourneyStage(id: "profile", title: "Your profile", status: .next),
        JourneyStage(id: "training", title: "Your first training pair", status: .next),
    ]

    private func examples(_ feedback: Feedback?, spoken: [SpokenEntry]) -> [Example] {
        (feedback?.focus_items ?? []).prefix(2).map { item in
            let source = spoken.first { $0.id.caseInsensitiveCompare(item.dictation_id) == .orderedSame }
            return Example(id: item.id, said: item.said, better: item.better, why: item.why,
                           app: source?.app ?? item.source_app ?? "Your Mac",
                           kind: item.severity == "error" ? .fix : .grow,
                           time: source?.date ?? now)
        }
    }

    private func dayCount(from first: Date?) -> Int {
        guard let first else { return 0 }
        let calendar = Calendar.current
        return (calendar.dateComponents([.day], from: first, to: calendar.startOfDay(for: now)).day ?? 0) + 1
    }

    /// Days in a row up to today, or up to yesterday if today hasn't started yet.
    private func streak(_ days: [Date]) -> Int {
        let calendar = Calendar.current
        let active = Set(days)
        func before(_ date: Date) -> Date { calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: date) ?? date) }
        var day = calendar.startOfDay(for: now)
        if !active.contains(day) { day = before(day) }
        var count = 0
        while active.contains(day) {
            count += 1
            day = before(day)
        }
        return count
    }

    private static var firstName: String {
        NSFullUserName().split(separator: " ").first.map(String.init) ?? ""
    }

    /// Whole-word match, ignoring case. Also accepts simple endings ("refined", "insights").
    static func says(_ word: String, in text: String) -> Bool {
        let stem = word.lowercased().hasSuffix("e") ? String(word.dropLast()) + "(e|es|ed|ing)" : word + "(s|es|ed|ing)?"
        return text.range(of: "\\b\(stem)\\b", options: [.regularExpression, .caseInsensitive]) != nil
    }
}
