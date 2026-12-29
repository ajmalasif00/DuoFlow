//
//  DashboardModels.swift
//  SpeechCoach
//
//  The one value every dashboard screen reads. Plain data, no logic
//  beyond display names.
//

import Foundation

protocol DashboardSource {
    func load() async -> DashboardSnapshot
}

enum JourneyState: String, Codable { case gettingToKnowYou, morning, evening, quietDay }

enum Area: String, Codable, CaseIterable, Identifiable {
    // This is also the spider chart's order: from the top, clockwise.
    case grammar, vocabulary, articulation, clarity, structure, politeness, fluency, globalEnglish

    var id: String { rawValue }

    var name: String {
        switch self {
        case .grammar: "Grammar"
        case .vocabulary: "Vocabulary"
        case .articulation: "Articulation"
        case .clarity: "Clarity"
        case .structure: "Structure"
        case .politeness: "Politeness and tone"
        case .fluency: "Fluency"
        case .globalEnglish: "Global English"
        }
    }

    /// What a high score sounds like, for "Strengths".
    var strength: String {
        switch self {
        case .grammar: "your sentences hold together well"
        case .vocabulary: "you find the right word"
        case .articulation: "you say things sharply"
        case .clarity: "people know what you need"
        case .structure: "your ideas connect"
        case .politeness: "you sound warm and respectful"
        case .fluency: "you speak smoothly"
        case .globalEnglish: "clients everywhere follow you"
        }
    }

    var purpose: String {
        switch self {
        case .grammar: "The small building blocks that make a sentence sound finished."
        case .vocabulary: "The words you reach for, and how precise they are."
        case .articulation: "Saying exactly what you mean, in fewer words."
        case .clarity: "Making it easy for people to know what you need."
        case .structure: "How your ideas connect and follow each other."
        case .politeness: "Matching your tone to the person and the app."
        case .fluency: "Your pace, your pauses and how smoothly you speak."
        case .globalEnglish: "Phrases that clients in any country understand."
        }
    }
}

enum FocusKind: String, Codable {
    case fix, grow
    var name: String { self == .fix ? "Fix" : "Grow" }
}

struct DashboardSnapshot: Codable {
    var userName: String
    var profession: String
    var journeyDay: Int              // days since the first dictation
    var activeDays: Int              // days with at least one dictation
    var streakDays: Int
    var lastActiveDate: Date?
    var state: JourneyState
    var weekReady: Bool
    var headline: String?
    var diagnosis: DiagnosisStatus?
    var stages: [JourneyStage]
    var areas: [AreaScore]           // 8, in Area order; empty before the reveal
    var training: TrainingPair?
    var comingUp: [PlannedAspect]
    var achieved: [AchievedAspect]
    var upgrade: Upgrade?
    var wordOfDay: WordOfDay?
    var momentsToday: [Example]
    var vocabulary: [VocabItem]
    var wordsToday: Int
    var pendingMoments: [Moment]
    /// Added to the brief's model: each active day, oldest first. The trail
    /// uses it for dates, the weekly check-in for "6 of 7 days".
    var activeDayDates: [Date] = []
}

// "DiagnosisProgress" in the brief; that name is already used by a view in RecapView.
struct DiagnosisStatus: Codable {
    var day, daysNeeded, words, wordsNeeded: Int
    var observation: String?
}

struct JourneyStage: Codable, Identifiable {
    var id: String
    var title: String
    var status: Status
    enum Status: String, Codable { case done, now, next }
}

struct AreaScore: Codable, Identifiable {
    var area: Area
    var start, now: Int
    var history: [Int]
    var aspects: [AspectScore]
    var id: String { area.rawValue }
}

struct AspectScore: Codable, Identifiable {
    var id, name: String
    var start, now: Int
    var status: Status
    var examples: [Example]
    enum Status: String, Codable {
        case strong, training, comingUp, achieved
        var name: String {
            switch self {
            case .strong: "Strong"
            case .training: "Training"
            case .comingUp: "Coming up"
            case .achieved: "Achieved"
            }
        }
    }
}

struct TrainingPair: Codable {
    var fix, grow: TrainingAspect
    var week, weeksTotal: Int
}

struct TrainingAspect: Codable {
    var area: Area
    var aspectID, name: String
    var start, now: Int
    var history: [Int]
    var todayEvidence: String
    var mastery: Double
    var masteryCaption: String
}

struct PlannedAspect: Codable, Identifiable {
    var id, name, reason: String
    var kind: FocusKind
}

struct AchievedAspect: Codable, Identifiable {
    var id, name, beforeAfter: String
    var date: Date
    var needsRefresh: Bool
}

struct Example: Codable, Identifiable {
    var id, said, better, why, app: String
    var kind: FocusKind
    var time: Date
}

struct Upgrade: Codable {
    var id, yourPhrase, mainApp, betterPhrase: String
    var timesSaid: Int
    var suggestions: [String]
    var practised: Int
    var usedToday: Int
    var usedSentence: String?
}

struct WordOfDay: Codable {
    var word, meaning, example: String
    var usedIn: String?
}

struct VocabItem: Codable, Identifiable {
    var id, text: String
    var better: String?
    var kind: Kind
    var status: Status
    var count: Int
    var oldCount, newCount: Int?
    var nextRecall: Date?
    // Added to the brief's model, for the Word detail page.
    var meaning: String?
    var contexts: [Example]?
    var usedSentences: [String]?
    enum Kind: String, Codable { case upgrade, newWord }
    enum Status: String, Codable { case upNext, learning, owned }
}

struct Moment: Codable, Identifiable, Equatable {
    var id: String
    var kind: Kind
    enum Kind: String, Codable, CaseIterable {
        case welcome, profileReveal, aspectAchieved, newChapter, levelUp, upgradeComplete, weeklyCheckIn, refresh
        /// The cases above are listed in the order moments are shown.
        var priority: Int { Self.allCases.firstIndex(of: self) ?? 0 }
    }
}
