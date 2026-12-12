//
//  Reviewer.swift
//  SpeechCoach — Phase 2b: the automatic evening review.
//
//  Once a day (default 9 PM, or at the next wake if the Mac was asleep), the app:
//    1. runs Export Today into ~/SpeechCoach/speech-engine/inbox/
//    2. runs `claude -p "review YYYY-MM-DD"` in ~/SpeechCoach/speech-engine
//    3. reads feedback/YYYY-MM-DD.json and shows it in the Recap window.
//
//  The coach is Claude Code: it sends that day's inbox file to Anthropic to analyse it.
//  The app itself sends nothing anywhere.
//

import AppKit
import UserNotifications

@Observable
final class Reviewer {

    enum Status: Equatable {
        case idle
        case running(since: Date)
        case failed(String)
        case done(Date)
    }

    private(set) var status: Status = .idle
    /// The newest feedback file, for the Recap window.
    private(set) var latest: Feedback?
    /// Set to ask the menu bar to open the Recap window (e.g. after a notification click).
    var recapRequest = 0

    // MARK: Settings

    enum Key {
        static let enabled = "eveningReviewEnabled"
        static let minutes = "eveningReviewMinutes"   // minutes after midnight
        static let lastDay = "eveningReviewLastDay"    // YYYY-MM-DD last reviewed
    }

    var isEnabled: Bool { UserDefaults.standard.object(forKey: Key.enabled) as? Bool ?? true }
    var reviewMinutes: Int { UserDefaults.standard.object(forKey: Key.minutes) as? Int ?? 21 * 60 }

    /// The longest a review may run before it's stopped.
    private let timeout: Duration = .seconds(10 * 60)

    static var engineURL: URL { DataFolder.url.appending(path: "speech-engine", directoryHint: .isDirectory) }
    static var feedbackURL: URL { engineURL.appending(path: "feedback", directoryHint: .isDirectory) }

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let notifications = NotificationHandler()

    init() {
        // Start automatic reviews tomorrow: today's dictations were app tests.
        if UserDefaults.standard.string(forKey: Key.lastDay) == nil {
            UserDefaults.standard.set(Self.dayString(.now), forKey: Key.lastDay)
        }
        latest = Self.loadNewestFeedback()
        notifications.onOpen = { [weak self] in self?.recapRequest += 1 }
    }

    // MARK: Schedule

    /// Starts checking every few minutes, and on wake, whether it's time to review.
    func startSchedule(database: Database) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 5 * 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.reviewIfDue(database: database) }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.reviewIfDue(database: database) }
        }
        reviewIfDue(database: database)
    }

    private func reviewIfDue(database: Database) {
        guard isEnabled, !isRunning else { return }
        let now = Date.now
        let today = Self.dayString(now)
        guard UserDefaults.standard.string(forKey: Key.lastDay) != today else { return }
        let midnight = Calendar.current.startOfDay(for: now)
        guard now >= midnight.addingTimeInterval(TimeInterval(reviewMinutes * 60)) else { return }
        Task { await review(database: database, automatic: true) }
    }

    var isRunning: Bool {
        if case .running = status { return true }
        return false
    }

    // MARK: Review

    /// Exports today, runs the coach, and loads its feedback.
    func review(database: Database, automatic: Bool = false) async {
        guard !isRunning else { return }
        let today = Self.dayString(.now)

        let count: Int
        do {
            count = try Exporter.exportToday(from: database).count
        } catch {
            return fail("Export failed: \(error.localizedDescription)")
        }
        guard count > 0 else {
            // Nothing to coach on. Count the day as done so we don't retry all evening.
            if automatic { UserDefaults.standard.set(today, forKey: Key.lastDay) }
            status = .idle
            print("[Review] No dictations today. Skipped.")
            return
        }
        guard let claude = Self.findClaude() else {
            return fail("Couldn't find the claude command. Is Claude Code installed?")
        }

        status = .running(since: .now)
        print("[Review] Reviewing \(count) dictation(s) for \(today)…")
        let feedbackFile = Self.feedbackURL.appending(path: today + ".json")
        let before = Self.modificationDate(feedbackFile)

        let result = await Self.run(claude, arguments: [
            "-p", "review \(today)",
            "--output-format", "json",
            // Never stop to ask: only reading and writing files in the engine folder is allowed.
            "--permission-mode", "dontAsk",
            "--allowedTools", "Read Write Edit Glob Grep",
        ], in: Self.engineURL, timeout: timeout)

        switch result {
        case .failure(let message):
            return fail(message)
        case .success(let output):
            if let error = Self.cliError(output) { return fail(error) }
        }

        // The coach must have written a fresh feedback file.
        guard let after = Self.modificationDate(feedbackFile), after != before,
              let feedback = Self.loadFeedback(feedbackFile) else {
            return fail("The coach finished but didn't write feedback/\(today).json.")
        }

        latest = feedback
        UserDefaults.standard.set(today, forKey: Key.lastDay)
        status = .done(.now)
        print("[Review] Done. Feedback in \(feedbackFile.path)")
        notifications.post(title: "Your speaking recap is ready",
                           body: feedback.summary ?? feedback.win)
    }

    private func fail(_ message: String) {
        print("[Review] ERROR: \(message)")
        status = .failed(message)
    }

    // MARK: Running claude

    private enum RunResult { case success(Data), failure(String) }

    /// Runs a command without blocking the app, and stops it after `timeout`.
    private static func run(_ executable: URL, arguments: [String], in folder: URL, timeout: Duration) async -> RunResult {
        let process = Process()
        process.executableURL = executable
        process.arguments = arguments
        process.currentDirectoryURL = folder
        var environment = ProcessInfo.processInfo.environment
        environment["PATH"] = [executable.deletingLastPathComponent().path,
                               "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"]
            .joined(separator: ":")
        process.environment = environment

        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        process.standardInput = FileHandle.nullDevice

        // Read output as it comes, so a full pipe can't stall the process.
        let collected = OutputCollector()
        output.fileHandleForReading.readabilityHandler = { handle in
            collected.append(handle.availableData)
        }

        // Set up the "finished" signal before starting, so a fast exit can't be missed.
        let exited = AsyncStream<Void> { continuation in
            process.terminationHandler = { _ in
                continuation.yield()
                continuation.finish()
            }
        }

        do {
            try process.run()
        } catch {
            return .failure("Couldn't start claude: \(error.localizedDescription)")
        }

        let watchdog = Task {
            try? await Task.sleep(for: timeout)
            if process.isRunning { process.terminate() }
        }
        for await _ in exited {}
        watchdog.cancel()
        output.fileHandleForReading.readabilityHandler = nil
        collected.append(output.fileHandleForReading.readDataToEndOfFile())

        if process.terminationReason == .uncaughtSignal {
            return .failure("The review took longer than \(timeout) and was stopped.")
        }
        if process.terminationStatus != 0 {
            let text = String(decoding: collected.data, as: UTF8.self).suffix(300)
            return .failure("claude exited with code \(process.terminationStatus): \(text)")
        }
        return .success(collected.data)
    }

    /// Reads `claude --output-format json` output. Returns a message if it reports an error.
    private static func cliError(_ data: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if object["is_error"] as? Bool == true {
            return "The coach reported an error: \(object["result"] as? String ?? "unknown")"
        }
        if let cost = object["total_cost_usd"] as? Double {
            print("[Review] Claude usage for this review: about $\(String(format: "%.2f", cost))")
        }
        return nil
    }

    /// Where Claude Code is installed. Apps don't get your Terminal PATH, so look in the usual places.
    static func findClaude() -> URL? {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let candidates = ["\(home)/.local/bin/claude", "/opt/homebrew/bin/claude",
                          "/usr/local/bin/claude", "\(home)/.claude/local/claude"]
        return candidates.map { URL(filePath: $0) }
            .first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }

    // MARK: Feedback files

    static func loadFeedback(_ url: URL) -> Feedback? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try JSONDecoder().decode(Feedback.self, from: data)
        } catch {
            print("[Review] Couldn't read \(url.lastPathComponent): \(error)")
            return nil
        }
    }

    /// The most recent feedback/YYYY-MM-DD.json, if any.
    static func loadNewestFeedback() -> Feedback? {
        let files = (try? FileManager.default.contentsOfDirectory(at: feedbackURL, includingPropertiesForKeys: nil)) ?? []
        let newest = files.filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
            .first
        return newest.flatMap { loadFeedback($0) }
    }

    private static func modificationDate(_ url: URL) -> Date? {
        (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
    }

    /// Your Mac's local date, e.g. 2026-12-12 (same as the export file name).
    static func dayString(_ date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }
}

/// Collects a process's output from a background thread.
nonisolated private final class OutputCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var buffer = Data()
    func append(_ chunk: Data) { lock.withLock { buffer.append(chunk) } }
    var data: Data { lock.withLock { buffer } }
}

/// Posts "recap ready" notifications and reports when one is clicked.
private final class NotificationHandler: NSObject, UNUserNotificationCenterDelegate {
    var onOpen: (() -> Void)?

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func post(title: String, body: String) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
        }
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            didReceive response: UNNotificationResponse) async {
        await MainActor.run { onOpen?() }
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

// MARK: - The feedback file (speech-engine/schema/feedback.schema.json)

nonisolated struct Feedback: Decodable {
    let date: String
    let metrics: Metrics
    let focus_items: [Issue]
    let win: String
    let practice_line: String
    let summary: String?
    let journey: Journey
    let also_noticed: Issue?

    struct Metrics: Decodable {
        let words_total: Int
        let dictations_total: Int
        let minutes_spoken: Double
        let grammar_errors_per_100_words: Double
    }

    struct Issue: Decodable, Identifiable {
        var id: String { dictation_id + said }
        let pattern: String
        let dictation_id: String
        let source_app: String?
        let said: String
        let better: String
        let why: String
        let severity: String
    }

    struct Journey: Decodable {
        let stage: String
        let diagnosis_progress: Diagnosis?
        let active_skill_name: String?
        let days_on_active_skill: Int?
        let event: String?
        let skills: [Skill]
    }

    struct Diagnosis: Decodable {
        let days_with_dictation: Int?
        let days_needed: Int?
        let words_total: Int?
        let words_needed: Int?
    }

    struct Skill: Decodable, Identifiable {
        var id: String { skill_id }
        let skill_id: String
        let name: String
        let state: String
        let baseline_rate: Double?
        let current_rate: Double?
        let percent_improved: Double?
    }
}
