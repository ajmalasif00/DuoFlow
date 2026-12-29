//
//  GrowthLevels.swift
//  SpeechCoach
//
//  The 18 growth animals and the rules for moving between them.
//  Tune the thresholds in this one table.
//

import Foundation

struct GrowthLevel: Identifiable, Equatable {
    let level: Int
    let animal: String
    let activeDays: Int
    var aspectsNeeded = 0

    var id: Int { level }
    /// 0...5. Each world has three animals.
    var world: Int { (level - 1) / 3 }
    var worldName: String { Self.worlds[world].name }
    /// The first animal of a new world gets "New chapter" instead of "Level up".
    var opensChapter: Bool { level > 1 && (level - 1) % 3 == 0 }
    var assetName: String { String(format: "animal-%02d-", level) + animal.lowercased() }

    static let worlds: [(name: String, motion: String)] = [
        ("The ground", "crawling"), ("The meadow", "scurrying"), ("The forest", "trotting"),
        ("The plains", "galloping"), ("Age of giants", "roaring"), ("The sky", "soaring"),
    ]

    static let all: [GrowthLevel] = [
        .init(level: 1, animal: "Ant", activeDays: 0),
        .init(level: 2, animal: "Beetle", activeDays: 2),
        .init(level: 3, animal: "Frog", activeDays: 4),
        .init(level: 4, animal: "Mouse", activeDays: 6),
        .init(level: 5, animal: "Squirrel", activeDays: 8),
        .init(level: 6, animal: "Rabbit", activeDays: 11),
        .init(level: 7, animal: "Fox", activeDays: 14),
        .init(level: 8, animal: "Wolf", activeDays: 18),
        .init(level: 9, animal: "Deer", activeDays: 23),
        .init(level: 10, animal: "Zebra", activeDays: 29),
        .init(level: 11, animal: "Horse", activeDays: 36),
        .init(level: 12, animal: "Cheetah", activeDays: 44),
        .init(level: 13, animal: "Raptor", activeDays: 54, aspectsNeeded: 2),
        .init(level: 14, animal: "Triceratops", activeDays: 65, aspectsNeeded: 2),
        .init(level: 15, animal: "T-rex", activeDays: 77, aspectsNeeded: 2),
        .init(level: 16, animal: "Pterodactyl", activeDays: 90, aspectsNeeded: 4),
        .init(level: 17, animal: "Quetzalcoatlus", activeDays: 110, aspectsNeeded: 4),
        .init(level: 18, animal: "Dragon", activeDays: 130, aspectsNeeded: 4),
    ]

    static func number(_ level: Int) -> GrowthLevel { all[min(max(level, 1), all.count) - 1] }
}

/// Where the user's animal is right now.
struct Growth: Equatable {
    let current: GrowthLevel
    let activeDays: Int
    let aspectsAchieved: Int
    /// Awake if they dictated today or yesterday; resting otherwise.
    let isAwake: Bool

    /// `highestReached` keeps the animal from ever shrinking.
    init(activeDays: Int, aspectsAchieved: Int, highestReached: Int = 1, lastActive: Date?, now: Date = .now) {
        let earned = GrowthLevel.all.prefix { $0.activeDays <= activeDays && $0.aspectsNeeded <= aspectsAchieved }.last
        current = GrowthLevel.number(max(earned?.level ?? 1, highestReached))
        self.activeDays = activeDays
        self.aspectsAchieved = aspectsAchieved

        let calendar = Calendar.current
        let daysAway = lastActive.flatMap {
            calendar.dateComponents([.day], from: calendar.startOfDay(for: $0), to: calendar.startOfDay(for: now)).day
        }
        // Someone brand new has an ant that is awake and waiting.
        isAwake = (daysAway ?? 0) <= 1
    }

    var next: GrowthLevel? {
        current.level < GrowthLevel.all.count ? GrowthLevel.number(current.level + 1) : nil
    }

    var daysToNext: Int { max((next?.activeDays ?? 0) - activeDays, 0) }

    /// "5 days to Deer", or what else the next animal needs.
    var nextCaption: String {
        guard let next else { return "You've reached the top of the trail" }
        if daysToNext > 0 { return "\(daysToNext) \(daysToNext == 1 ? "day" : "days") to \(next.animal)" }
        return "Achieve \(next.aspectsNeeded) aspects to become a \(next.animal)"
    }

    /// 0...1 towards the next animal.
    var progressToNext: Double {
        guard let next else { return 1 }
        if daysToNext == 0 { return Double(min(aspectsAchieved, next.aspectsNeeded)) / Double(max(next.aspectsNeeded, 1)) }
        let span = Double(next.activeDays - current.activeDays)
        return min(max(Double(activeDays - current.activeDays) / max(span, 1), 0), 1)
    }
}
