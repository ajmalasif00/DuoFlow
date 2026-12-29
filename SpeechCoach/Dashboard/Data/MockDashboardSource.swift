//
//  MockDashboardSource.swift
//  SpeechCoach
//
//  Ready-made snapshots for previews and the Debug menu. No real data.
//

import Foundation

struct MockDashboardSource: DashboardSource {
    enum Kind: String, CaseIterable, Hashable {
        case evening, morning, gettingToKnowYou, quietDay, weekEnd, empty

        var name: String {
            switch self {
            case .evening: "Evening"
            case .morning: "Morning"
            case .gettingToKnowYou: "Getting to know you"
            case .quietDay: "Quiet day"
            case .weekEnd: "Week's end"
            case .empty: "Brand new"
            }
        }
    }

    let kind: Kind

    func load() async -> DashboardSnapshot { Self.snapshot(kind) }

    static func snapshot(_ kind: Kind) -> DashboardSnapshot {
        var s = evening
        switch kind {
        case .evening:
            break
        case .morning:
            s.state = .morning
            s.momentsToday = []
            s.wordsToday = 0
            s.upgrade?.practised = 0
            s.upgrade?.usedToday = 0
            s.upgrade?.usedSentence = nil
        case .quietDay:
            s.state = .quietDay
            s.momentsToday = []
            s.wordsToday = 0
            s.streakDays = 6
            s.lastActiveDate = daysAgo(1)
            s.upgrade?.practised = 0
            s.upgrade?.usedToday = 0
            s.upgrade?.usedSentence = nil
        case .weekEnd:
            s.weekReady = true
            s.pendingMoments = [Moment(id: "week-sample", kind: .weeklyCheckIn)]
        case .gettingToKnowYou:
            s = beginner
            s.journeyDay = 3
            s.activeDays = 3
            s.activeDayDates = (0..<3).reversed().map { daysAgo($0) }
            s.streakDays = 3
            s.lastActiveDate = .now
            s.wordsToday = 260
            s.diagnosis = DiagnosisStatus(day: 3, daysNeeded: 5, words: 820, wordsNeeded: 1500,
                                            observation: "You ask a lot of questions, which helps collaboration.")
        case .empty:
            s = beginner
        }
        return s
    }

    // MARK: Building blocks

    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
    }

    private static func at(_ hour: Int, _ minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    /// 14 days that climb unevenly from start to now.
    private static func climb(_ start: Int, _ now: Int) -> [Int] {
        let wobble = [0, 1, -1, 1, 2, -1, 0, 1, -2, 0, 1, -1, 1, 0]
        return (0..<14).map { start + Int((Double(now - start) * Double($0) / 13).rounded()) + wobble[$0] }
    }

    private static let beginner = DashboardSnapshot(
        userName: "Ajmal", profession: "Designer", journeyDay: 0, activeDays: 0, streakDays: 0, lastActiveDate: nil,
        state: .gettingToKnowYou, weekReady: false, headline: nil,
        diagnosis: DiagnosisStatus(day: 0, daysNeeded: 5, words: 0, wordsNeeded: 1500, observation: nil),
        stages: EngineDashboardSource.firstStages, areas: [], training: nil, comingUp: [], achieved: [], upgrade: nil,
        wordOfDay: sampleWord, momentsToday: [], vocabulary: [], wordsToday: 0, pendingMoments: []
    )

    private static let evening: DashboardSnapshot = {
        var word = sampleWord
        word.usedIn = nil
        return DashboardSnapshot(
            userName: "Ajmal", profession: "Designer", journeyDay: 18, activeDays: 18, streakDays: 6, lastActiveDate: .now,
            state: .evening, weekReady: false,
            headline: "Your politeness and tone improved 26% in 3 weeks.",
            diagnosis: nil, stages: sampleStages, areas: sampleAreas,
            training: TrainingPair(
                fix: TrainingAspect(area: .grammar, aspectID: "articles", name: "a / an / the", start: 52, now: 68,
                                    history: climb(52, 68), todayEvidence: "Today: “a new laptop” ✓ · 2 slips, was 7",
                                    mastery: 0.7, masteryCaption: "2 more good days to achieve"),
                grow: TrainingAspect(area: .politeness, aspectID: "softening", name: "softening requests", start: 50, now: 63,
                                     history: climb(50, 63), todayEvidence: "Today: “could you take a look” ✓ · used 3×",
                                     mastery: 0.5, masteryCaption: "3 more good days to achieve"),
                week: 2, weeksTotal: 2),
            comingUp: [
                PlannedAspect(id: "linking_ideas", name: "connecting ideas", reason: "Clients notice this", kind: .grow),
                PlannedAspect(id: "prepositions", name: "small linking words", reason: "You do this most", kind: .fix),
                PlannedAspect(id: "precise_words", name: "precise words", reason: "You're nearly there already", kind: .grow),
                PlannedAspect(id: "plurals", name: "plurals", reason: "A quick one to settle", kind: .fix),
            ],
            achieved: sampleAchieved,
            upgrade: Upgrade(id: "errand", yourPhrase: "getting out of office to buy something", mainApp: "Slack",
                             betterPhrase: "stepping out for an errand", timesSaid: 6,
                             suggestions: ["I'm stepping out for an errand, back by four.",
                                           "I was stepping out for an errand when you called.",
                                           "She's stepping out for an errand before the review."],
                             practised: 3, usedToday: 2,
                             usedSentence: "I'm stepping out for an errand, can we talk at four?"),
            wordOfDay: word, momentsToday: sampleExamples, vocabulary: sampleVocabulary, wordsToday: 1240, pendingMoments: [],
            activeDayDates: (0..<18).reversed().map { daysAgo($0) })
    }()

    static let sampleWord = WordOfDay(word: "friction", meaning: "Anything that slows a person down or makes a task harder.",
                                      example: "We removed one step to reduce friction at checkout.", usedIn: nil)

    static let sampleStages = [
        JourneyStage(id: "diagnosis", title: "Getting to know you", status: .done),
        JourneyStage(id: "profile", title: "Your profile", status: .done),
        JourneyStage(id: "pair-1", title: "Pair 1 · past tense + clarity", status: .done),
        JourneyStage(id: "pair-2", title: "pair 2", status: .now),
        JourneyStage(id: "structure", title: "structure", status: .next),
    ]

    static let sampleAchieved = [
        AchievedAspect(id: "past_tense", name: "past tense", beforeAfter: "6 slips a day → 1", date: daysAgo(5), needsRefresh: false),
        AchievedAspect(id: "clear_asks", name: "clear requests", beforeAfter: "2 clear asks a day → 7", date: daysAgo(4), needsRefresh: true),
    ]

    static let sampleExamples = [
        Example(id: "e1", said: "I bought new laptop for the team", better: "I bought a new laptop for the team",
                why: "One of many, mentioned for the first time, takes “a”.", app: "Slack", kind: .fix, time: at(15, 12)),
        Example(id: "e2", said: "Send me the file today", better: "Could you send me the file today?",
                why: "A question sounds like a request, not an order.", app: "Mail", kind: .grow, time: at(11, 40)),
    ]

    // MARK: Areas

    private static func example(_ id: String, _ said: String, _ better: String, _ why: String, _ kind: FocusKind = .grow,
                                _ app: String = "Slack", _ hour: Int = 12) -> Example {
        Example(id: id, said: said, better: better, why: why, app: app, kind: kind, time: at(hour, 5))
    }

    private static func aspect(_ id: String, _ start: Int, _ now: Int, _ status: AspectScore.Status,
                               _ examples: [Example] = []) -> AspectScore {
        AspectScore(id: id, name: AspectGuide.guide(id)?.name ?? id, start: start, now: now, status: status, examples: examples)
    }

    static let sampleAreas: [AreaScore] = [
        AreaScore(area: .grammar, start: 52, now: 68, history: climb(52, 68), aspects: [
            aspect("past_tense", 48, 78, .achieved, [example("g1", "Yesterday I go to the office", "Yesterday I went to the office", "It's finished, so use the past form.", .fix)]),
            aspect("articles", 52, 68, .training, [
                sampleExamples[0],
                example("g2", "We need good reason for this", "We need a good reason for this", "“Reason” can be counted, so it takes “a”.", .fix, "Mail", 10),
                example("g3", "Can you open the Figma", "Can you open Figma", "Names of apps don't take “the”.", .fix, "Slack", 16),
            ]),
            aspect("agreement", 58, 66, .comingUp, [example("g4", "She don't like the new design", "She doesn't like the new design", "He, she and it take “doesn't”.", .fix)]),
            aspect("plurals", 60, 67, .comingUp),
            aspect("prepositions", 50, 58, .comingUp, [example("g5", "We discussed about the pricing", "We discussed the pricing", "“Discuss” already means “talk about”.", .fix)]),
        ]),
        AreaScore(area: .vocabulary, start: 64, now: 70, history: climb(64, 70), aspects: [
            aspect("word_range", 66, 72, .strong),
            aspect("precise_words", 60, 66, .comingUp, [example("v1", "Please do the changes", "Please update the header and the footer", "Naming the change saves a follow-up question.")]),
            aspect("collocations", 63, 69, .strong, [example("v2", "I did a mistake in the file", "I made a mistake in the file", "We “make” mistakes.")]),
            aspect("phrasal_verbs", 65, 71, .strong),
        ]),
        AreaScore(area: .articulation, start: 48, now: 56, history: climb(48, 56), aspects: [
            aspect("sharper_phrasing", 46, 55, .comingUp, [example("a1", "We should make it more easy to understand", "We should simplify it", "One exact word does the work of six.")]),
            aspect("more_with_less", 50, 57, .comingUp),
        ]),
        AreaScore(area: .clarity, start: 60, now: 66, history: climb(60, 66), aspects: [
            aspect("clear_asks", 58, 72, .achieved, [example("c1", "Can you see this once", "Could you review this by 4 pm?", "It says what to do and by when.")]),
            aspect("concise", 61, 62, .comingUp),
        ]),
        AreaScore(area: .structure, start: 55, now: 60, history: climb(55, 60), aspects: [
            aspect("linking_ideas", 52, 57, .comingUp, [example("s1", "The client liked it. We need to change the colour.", "The client liked it, but we need to change the colour.", "“But” shows how the two ideas connect.")]),
            aspect("sentence_range", 58, 63, .comingUp),
        ]),
        AreaScore(area: .politeness, start: 50, now: 63, history: climb(50, 63), aspects: [
            aspect("softening", 50, 63, .training, [
                sampleExamples[1],
                example("p1", "I want this by tomorrow", "Would tomorrow work for you?", "It leaves room for the other person to answer.", .grow, "Slack", 14),
                example("p2", "You didn't reply to my mail", "Did you get a chance to see my email?", "It asks without blaming.", .grow, "Mail", 17),
            ]),
            aspect("right_tone", 52, 64, .strong),
            aspect("not_blunt", 49, 61, .comingUp),
        ]),
        AreaScore(area: .fluency, start: 70, now: 72, history: climb(70, 72), aspects: [
            aspect("pace", 74, 76, .strong), aspect("pauses", 68, 70, .strong), aspect("repeats", 69, 71, .strong),
        ]),
        AreaScore(area: .globalEnglish, start: 58, now: 64, history: climb(58, 64), aspects: [
            aspect("global_phrases", 58, 64, .comingUp, [
                example("i1", "Please do the needful", "Could you please handle this?", "Regional. Clients outside India may not know it."),
                example("i2", "I will share the same", "I'll share it", "Regional. “It” is clearer everywhere."),
            ]),
        ]),
    ]

    // MARK: Words

    static let sampleVocabulary: [VocabItem] = [
        VocabItem(id: "w-basically", text: "basically", better: "in short", kind: .upgrade, status: .upNext, count: 50, meaning: "Use it once to sum up, then leave it out.",
                  contexts: [example("x1", "Basically we need to change the flow", "In short, we need to change the flow", "It tells people a summary is coming.")]),
        VocabItem(id: "w-do-changes", text: "do the changes", better: "make the changes", kind: .upgrade, status: .upNext, count: 21),
        VocabItem(id: "w-very-good", text: "very good", better: "excellent", kind: .upgrade, status: .upNext, count: 14),
        VocabItem(id: "errand", text: "getting out of office to buy something", better: "stepping out for an errand", kind: .upgrade, status: .learning, count: 6,
                  nextRecall: daysAgo(-2), meaning: "Leaving for a short time to do a small task.",
                  contexts: [example("x2", "I am getting out of office to buy something", "I'm stepping out for an errand", "Shorter, and how people say it at work.")],
                  usedSentences: ["I'm stepping out for an errand, can we talk at four?"]),
        VocabItem(id: "w-easy", text: "make it more easy", better: "simplify", kind: .upgrade, status: .learning, count: 9, nextRecall: daysAgo(-4)),
        VocabItem(id: "w-revert", text: "revert back", better: "get back to you", kind: .upgrade, status: .owned, count: 18, oldCount: 18, newCount: 2,
                  usedSentences: ["I'll get back to you by Friday."]),
        VocabItem(id: "w-issue", text: "some issue", better: "a layout problem", kind: .upgrade, status: .owned, count: 12, oldCount: 12, newCount: 3),
        VocabItem(id: "n-friction", text: "friction", kind: .newWord, status: .learning, count: 0, meaning: sampleWord.meaning),
        VocabItem(id: "n-nuance", text: "nuance", kind: .newWord, status: .learning, count: 0, meaning: "A small but important difference."),
        VocabItem(id: "n-streamline", text: "streamline", kind: .newWord, status: .owned, count: 3, meaning: "To make something simpler and faster.",
                  usedSentences: ["Let's streamline the sign-up."]),
    ]
}
