//
//  DashboardStore.swift
//  SpeechCoach
//
//  Holds the snapshot every screen reads, works out the growth animal,
//  and queues the moments. It never writes to the dictations or the engine's files.
//

import Foundation

/// The little the dashboard itself has to remember between launches.
struct DashboardMemory: Codable {
    var highestLevel = 0
    var celebratedLevel = 0
    var seenMoments: Set<String> = []
    /// Upgrade id → sentences practised.
    var practised: [String: Int] = [:]
    /// Aspects the user swapped into the next pair, newest first.
    var nextPair: [String] = []
    var profession: String?

    private static let key = "dashboardMemory"

    static func loadSaved() -> DashboardMemory {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode(DashboardMemory.self, from: data) else { return .init() }
        return saved
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) { UserDefaults.standard.set(data, forKey: Self.key) }
    }
}

@Observable
final class DashboardStore {
    enum Source: Hashable {
        case real
        case mock(MockDashboardSource.Kind)
    }

    private(set) var source: Source
    private(set) var snapshot: DashboardSnapshot?
    private(set) var growth = Growth(activeDays: 0, aspectsAchieved: 0, lastActive: nil)
    /// The moment on screen, if any.
    private(set) var moment: Moment?

    /// Mock data never touches the saved copy, so testing can't change real progress.
    private(set) var memory: DashboardMemory {
        didSet { if source == .real { memory.save() } }
    }

    init(source: Source = .real) {
        self.source = source
        memory = source == .real ? .loadSaved() : Self.mockMemory(source)
    }

    private static func mockMemory(_ source: Source) -> DashboardMemory {
        var memory = DashboardMemory()
        // Only the brand-new user meets the Welcome moment.
        if source != .mock(.empty) { memory.seenMoments = ["welcome"] }
        return memory
    }

    // MARK: Loading

    func use(_ newSource: Source) async {
        source = newSource
        memory = newSource == .real ? .loadSaved() : Self.mockMemory(newSource)
        moment = nil
        await refresh()
    }

    func refresh() async {
        let requested = source
        let loader: DashboardSource = switch requested {
        case .real: EngineDashboardSource(profession: memory.profession)
        case .mock(let kind): MockDashboardSource(kind: kind)
        }
        let loaded = await loader.load()
        // The source may have been switched while this was loading.
        guard requested == source else { return }
        apply(loaded)
    }

    private func apply(_ new: DashboardSnapshot) {
        snapshot = new
        updateGrowth(new)
        showNextMoment()
    }

    private func updateGrowth(_ snapshot: DashboardSnapshot) {
        growth = Growth(activeDays: snapshot.activeDays, aspectsAchieved: snapshot.achieved.count,
                        highestReached: memory.highestLevel, lastActive: snapshot.lastActiveDate)
        guard growth.current.level > memory.highestLevel else { return }
        // The first time the dashboard opens, start quietly at the current animal.
        if memory.highestLevel == 0 { memory.celebratedLevel = growth.current.level }
        memory.highestLevel = growth.current.level
    }

    // MARK: Moments

    /// The animal before the level change being celebrated.
    var previousLevel: GrowthLevel {
        let from = memory.celebratedLevel < growth.current.level ? memory.celebratedLevel : growth.current.level - 1
        return GrowthLevel.number(from)
    }

    /// Everything waiting to be shown, most important first.
    var momentQueue: [Moment] {
        var queue = snapshot?.pendingMoments ?? []
        queue.append(Moment(id: "welcome", kind: .welcome))
        if growth.current.level > memory.celebratedLevel, memory.celebratedLevel > 0 {
            let passed = (memory.celebratedLevel + 1)...growth.current.level
            let chapter = passed.contains { GrowthLevel.number($0).opensChapter }
            queue.append(Moment(id: "level-\(growth.current.level)", kind: chapter ? .newChapter : .levelUp))
        }
        return queue
            .filter { !memory.seenMoments.contains($0.id) }
            .sorted { $0.kind.priority < $1.kind.priority }
    }

    /// The week's check-in waits behind its banner instead of opening by itself.
    var weeklyMoment: Moment? { momentQueue.first { $0.kind == .weeklyCheckIn } }

    private func showNextMoment() {
        guard moment == nil, snapshot != nil else { return }
        moment = momentQueue.first { $0.kind != .weeklyCheckIn }
    }

    func present(_ moment: Moment) { self.moment = moment }

    /// Opens a waiting moment of this kind, e.g. from a notification.
    func presentWaiting(_ kind: Moment.Kind) {
        if let waiting = momentQueue.first(where: { $0.kind == kind }) { moment = waiting }
    }

    func dismissMoment() {
        guard let shown = moment else { return }
        memory.seenMoments.insert(shown.id)
        if shown.kind == .levelUp || shown.kind == .newChapter { memory.celebratedLevel = growth.current.level }
        moment = nil
        showNextMoment()
    }

    // MARK: Things the user does here

    func setProfession(_ profession: String) async {
        memory.profession = profession
        await refresh()
    }

    /// Sentences practised for the upgrade, 0...3.
    func practised(_ upgrade: Upgrade) -> Int {
        min(upgrade.practised + (memory.practised[upgrade.id] ?? 0), 3)
    }

    func recordPractice(_ id: String) {
        memory.practised[id, default: 0] += 1
    }

    /// Coming up, with the user's swaps moved to the front.
    var comingUp: [PlannedAspect] {
        let planned = snapshot?.comingUp ?? []
        let chosen = memory.nextPair.compactMap { id in planned.first { $0.id == id } }
        return chosen + planned.filter { !memory.nextPair.contains($0.id) }
    }

    /// The next pair is the first Fix and the first Grow in the list.
    func isInNextPair(_ aspect: PlannedAspect) -> Bool {
        comingUp.first { $0.kind == aspect.kind }?.id == aspect.id
    }

    func swapIntoNextPair(_ aspect: PlannedAspect) {
        memory.nextPair.removeAll { $0 == aspect.id }
        memory.nextPair.insert(aspect.id, at: 0)
    }

    var ownedCount: Int { snapshot?.vocabulary.filter { $0.status == .owned }.count ?? 0 }

    // MARK: Looking things up

    func areaScore(_ area: Area) -> AreaScore? { snapshot?.areas.first { $0.area == area } }

    func aspect(_ id: String) -> (area: Area, score: AspectScore)? {
        for area in snapshot?.areas ?? [] {
            if let found = area.aspects.first(where: { $0.id == id }) { return (area.area, found) }
        }
        return nil
    }

    func trainingAspect(_ id: String) -> (kind: FocusKind, aspect: TrainingAspect)? {
        guard let pair = snapshot?.training else { return nil }
        if pair.fix.aspectID == id { return (.fix, pair.fix) }
        if pair.grow.aspectID == id { return (.grow, pair.grow) }
        return nil
    }

    var trainingAreas: [Area: FocusKind] {
        guard let pair = snapshot?.training else { return [:] }
        return [pair.grow.area: .grow].merging([pair.fix.area: .fix]) { $1 }
    }

    #if DEBUG
    /// Debug menu: changes the mock's active days and achieved aspects.
    func debugGrowth(activeDays: Int, achieved: Int) {
        guard source != .real, var changed = snapshot else { return }
        changed.activeDays = activeDays
        if let sample = changed.achieved.first ?? MockDashboardSource.sampleAchieved.first {
            changed.achieved = (0..<achieved).map {
                var copy = sample
                copy.id = "\(sample.id)-\($0)"
                return copy
            }
        }
        memory.highestLevel = 0
        memory.celebratedLevel = 0
        apply(changed)
    }

    /// Debug menu: enough active days and aspects for the next animal.
    func debugReachNextLevel() {
        guard source != .real, let next = growth.next, var changed = snapshot else { return }
        changed.activeDays = next.activeDays
        while changed.achieved.count < next.aspectsNeeded, var sample = MockDashboardSource.sampleAchieved.first {
            sample.id += "-\(changed.achieved.count)"
            changed.achieved.append(sample)
        }
        apply(changed)
    }
    #endif
}
