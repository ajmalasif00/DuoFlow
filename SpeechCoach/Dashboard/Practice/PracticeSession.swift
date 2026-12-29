//
//  PracticeSession.swift
//  SpeechCoach
//
//  Practice mode for the dashboard. It has its own transcriber, completely
//  separate from dictation: nothing is saved, pasted or sent anywhere.
//

import Foundation

@Observable
final class PracticeSession {
    enum State: CaseIterable { case idle, listening, checking, passed, tryAgain }

    private(set) var state: State = .idle
    private(set) var activeID: String?
    var liveText: String { transcriber.liveText }

    /// Practice never starts while a dictation is in progress.
    @ObservationIgnored var isDictating: () -> Bool = { false }

    private let transcriber = Transcriber()
    @ObservationIgnored private var startTask: Task<Bool, Never>?
    @ObservationIgnored private var limitTask: Task<Void, Never>?
    @ObservationIgnored private var resetTask: Task<Void, Never>?
    @ObservationIgnored private var phrase = ""
    @ObservationIgnored private var isDiscarded = false
    @ObservationIgnored private var onPass: () -> Void = {}

    /// Stops by itself if the user walks away.
    private let longest: Duration = .seconds(20)

    // MARK: Start and finish

    func toggle(id: String, phrase: String, onPass: @escaping () -> Void) {
        switch state {
        case .listening where activeID == id: finish()
        case .listening, .checking: break
        case .idle, .passed, .tryAgain: start(id: id, phrase: phrase, onPass: onPass)
        }
    }

    private func start(id: String, phrase: String, onPass: @escaping () -> Void) {
        guard !isDictating() else { return }
        resetTask?.cancel()
        isDiscarded = false
        activeID = id
        self.phrase = phrase
        self.onPass = onPass
        state = .listening

        let localeID = UserDefaults.standard.string(forKey: SettingsKey.localeID) ?? SettingsKey.defaultLocaleID
        startTask = Task {
            do {
                // logText off: practice sentences never reach the console either.
                try await transcriber.start(localeID: localeID, logText: false)
                return true
            } catch {
                print("[Practice] Could not start listening: \(error.localizedDescription)")
                if state == .listening { show(.tryAgain) }
                return false
            }
        }
        limitTask = Task {
            try? await Task.sleep(for: longest)
            if !Task.isCancelled { finish() }
        }
    }

    private func finish() {
        guard state == .listening else { return }
        state = .checking
        limitTask?.cancel()
        Task {
            // Wait until the mic is really off, so a new start can't overlap.
            let started = await startTask?.value ?? false
            let heard = started ? await transcriber.stop().rawText : ""
            if isDiscarded {
                state = .idle
                activeID = nil
            } else if Self.contains(phrase: phrase, in: heard) {
                onPass()
                show(.passed)
            } else {
                show(.tryAgain)
            }
        }
    }

    /// Stops without judging, e.g. when the page closes or a dictation starts.
    func cancel(id: String? = nil) {
        guard id == nil || id == activeID else { return }
        isDiscarded = true
        resetTask?.cancel()
        switch state {
        case .listening: finish()
        case .checking: break // Already stopping.
        case .idle, .passed, .tryAgain: state = .idle
        }
    }

    private func show(_ result: State) {
        limitTask?.cancel()
        state = result
        resetTask = Task {
            try? await Task.sleep(for: .seconds(2.5))
            if !Task.isCancelled, state == result { state = .idle }
        }
    }

    // MARK: The pass rule

    /// Small words that may differ without changing the phrase.
    private static let smallWords: Set<String> = ["a", "an", "the", "to", "for", "of", "in", "on", "at", "and", "or",
                                                  "i", "you", "we", "it", "is", "are", "be", "my", "your"]

    /// True if every key word of the phrase was said, ignoring case and punctuation.
    static func contains(phrase: String, in heard: String) -> Bool {
        func words(_ text: String) -> [String] { Polisher.words(text.replacingOccurrences(of: "\u{2019}", with: "'")) }
        let all = words(phrase)
        let key = all.filter { !smallWords.contains($0) }
        let wanted = key.isEmpty ? all : key
        return !wanted.isEmpty && Set(wanted).isSubset(of: Set(words(heard)))
    }
}
