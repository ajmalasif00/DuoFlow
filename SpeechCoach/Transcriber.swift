//
//  Transcriber.swift
//  SpeechCoach
//
//  Listens to the microphone and turns speech into text on this Mac,
//  using Apple's SpeechAnalyzer + SpeechTranscriber.
//
//  Audio only ever lives in memory while you speak. It is never written to disk.
//

import AVFoundation
import CoreMedia
import Speech

/// One word with its timing and how sure the transcriber was.
struct TranscribedWord: Codable, Sendable {
    let word: String
    let startMs: Int?
    let endMs: Int?
    let confidence: Double?

    enum CodingKeys: String, CodingKey {
        case word
        case startMs = "start_ms"
        case endMs = "end_ms"
        case confidence
    }
}

extension TranscribedWord {
    /// Words below this confidence are highlighted in History and flagged in the console.
    /// 0.75 catches the misheard words seen in testing ("climb", "backed").
    static let lowConfidenceThreshold = 0.75

    var isLowConfidence: Bool {
        (confidence ?? 1) < Self.lowConfidenceThreshold
    }
}

/// The finished result of one dictation.
struct Transcript {
    let locale: String
    /// Exactly what the transcriber returned. Never edited.
    let rawText: String
    let words: [TranscribedWord]
}

enum TranscriberError: LocalizedError {
    case noSupportedLocale
    case noCompatibleAudioFormat

    var errorDescription: String? {
        switch self {
        case .noSupportedLocale: "Neither the chosen language nor en-US is supported by the on-device transcriber."
        case .noCompatibleAudioFormat: "The transcriber couldn't agree on an audio format with the microphone."
        }
    }
}

@Observable
final class Transcriber {
    /// Finalized text plus the live (volatile) guess. Used by the live pill in Step 3.
    private(set) var liveText = ""

    private var finalized = AttributedString()
    private var volatile = AttributedString()

    private var analyzer: SpeechAnalyzer?
    private var feeder: AudioFeeder?
    private var resultsTask: Task<Void, Never>?
    private var localeID = ""
    /// Off in excluded apps, so their text never reaches the console.
    private var logText = true

    // MARK: Start and stop

    /// Prepares the model and starts listening to the microphone.
    func start(localeID requestedID: String, logText: Bool = true) async throws {
        self.logText = logText
        finalized = AttributedString()
        volatile = AttributedString()
        liveText = ""

        let locale = try await Self.resolveLocale(requestedID)
        localeID = locale.identifier(.bcp47)

        // Ask for live results, word timings and confidence.
        let module = SpeechTranscriber(
            locale: locale,
            transcriptionOptions: [],
            reportingOptions: [.volatileResults],
            attributeOptions: [.audioTimeRange, .transcriptionConfidence]
        )

        try await Self.ensureModelInstalled(for: module, locale: locale)

        // Convert the mic's audio into the format the analyzer likes best.
        let feeder = AudioFeeder()
        guard let analyzerFormat = await SpeechAnalyzer.bestAvailableAudioFormat(
            compatibleWith: [module],
            considering: feeder.micFormat
        ) else {
            throw TranscriberError.noCompatibleAudioFormat
        }
        print("[Transcriber] Mic format: \(feeder.micFormat)")
        print("[Transcriber] Analyzer format: \(analyzerFormat)")

        let analyzer = SpeechAnalyzer(modules: [module])
        try await analyzer.prepareToAnalyze(in: analyzerFormat)

        // Read results as they arrive.
        resultsTask = Task { [weak self] in
            do {
                for try await result in module.results {
                    self?.handle(result)
                }
            } catch {
                print("[Transcriber] Results error: \(error)")
            }
        }

        try await analyzer.start(inputSequence: feeder.stream)
        try feeder.start(converting: analyzerFormat)

        self.analyzer = analyzer
        self.feeder = feeder
        print("[Transcriber] Listening (\(localeID))…")
    }

    /// Stops the mic, waits for the final text and returns it.
    func stop() async -> Transcript {
        feeder?.stop()
        do {
            try await analyzer?.finalizeAndFinishThroughEndOfInput()
        } catch {
            print("[Transcriber] Finalize error: \(error)")
        }
        await resultsTask?.value

        if logText && !volatile.characters.isEmpty {
            print("[Transcriber] Warning: live text was never finalized: \"\(String(volatile.characters))\"")
        }

        let transcript = Transcript(
            locale: localeID,
            rawText: String(finalized.characters),
            words: Self.words(from: finalized)
        )

        analyzer = nil
        feeder = nil
        resultsTask = nil
        return transcript
    }

    // MARK: Results

    private func handle(_ result: SpeechTranscriber.Result) {
        if result.isFinal {
            finalized.append(result.text)
            volatile = AttributedString()
            if logText { print("[Transcriber] Final: \"\(String(result.text.characters))\"") }
        } else {
            volatile = result.text
            if logText { print("[Transcriber] Live:  \"\(String(result.text.characters))\"") }
        }
        liveText = String(finalized.characters) + String(volatile.characters)
    }

    /// Splits the result into words with timings and confidence.
    private static func words(from text: AttributedString) -> [TranscribedWord] {
        var words: [TranscribedWord] = []
        for run in text.runs {
            let word = String(text[run.range].characters).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !word.isEmpty else { continue }

            let timeRange = run[AttributeScopes.SpeechAttributes.TimeRangeAttribute.self]
            let confidence = run[AttributeScopes.SpeechAttributes.ConfidenceAttribute.self]

            words.append(TranscribedWord(
                word: word,
                startMs: timeRange.map { Int(($0.start.seconds * 1000).rounded()) },
                endMs: timeRange.map { Int(($0.end.seconds * 1000).rounded()) },
                confidence: confidence
            ))
        }
        return words
    }

    // MARK: Locale and model

    /// Uses the requested locale if supported, otherwise en-US.
    private static func resolveLocale(_ requestedID: String) async throws -> Locale {
        let supported = await SpeechTranscriber.supportedLocales
        let english = supported
            .filter { $0.language.languageCode?.identifier == "en" }
            .map { $0.identifier(.bcp47) }
            .sorted()
        print("[Transcriber] Supported English locales: \(english.joined(separator: ", "))")

        if let match = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: requestedID)) {
            let matchID = match.identifier(.bcp47)
            if matchID.lowercased() != requestedID.lowercased() {
                print("[Transcriber] Note: asked for \(requestedID), Apple offered the equivalent \(matchID)")
            }
            return match
        }

        print("[Transcriber] \(requestedID) is NOT supported. Falling back to en-US.")
        guard let fallback = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: "en-US")) else {
            throw TranscriberError.noSupportedLocale
        }
        return fallback
    }

    /// Downloads the speech model for this locale if it isn't on the Mac yet.
    private static func ensureModelInstalled(for module: SpeechTranscriber, locale: Locale) async throws {
        let id = locale.identifier(.bcp47)
        let installed = await SpeechTranscriber.installedLocales.map { $0.identifier(.bcp47) }
        if installed.contains(id) {
            print("[Transcriber] Speech model for \(id) is installed.")
            return
        }
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
            print("[Transcriber] Downloading speech model for \(id)… (first time only)")
            try await request.downloadAndInstall()
            print("[Transcriber] Download finished.")
        }
    }
}

/// Captures the microphone and hands audio to the analyzer.
/// Runs off the main thread, because the mic delivers audio on its own thread.
nonisolated final class AudioFeeder: @unchecked Sendable {
    private let engine = AVAudioEngine()
    let stream: AsyncStream<AnalyzerInput>
    private let continuation: AsyncStream<AnalyzerInput>.Continuation

    init() {
        (stream, continuation) = AsyncStream.makeStream(of: AnalyzerInput.self)
    }

    var micFormat: AVAudioFormat {
        engine.inputNode.outputFormat(forBus: 0)
    }

    func start(converting target: AVAudioFormat) throws {
        let input = engine.inputNode
        let source = input.outputFormat(forBus: 0)
        let converter = source == target ? nil : AVAudioConverter(from: source, to: target)
        converter?.primeMethod = .none

        input.installTap(onBus: 0, bufferSize: 4096, format: source) { [continuation] buffer, _ in
            guard let output = Self.convert(buffer, with: converter, to: target) else { return }
            continuation.yield(AnalyzerInput(buffer: output))
        }
        engine.prepare()
        try engine.start()
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        continuation.finish()
    }

    private static func convert(_ buffer: AVAudioPCMBuffer, with converter: AVAudioConverter?, to format: AVAudioFormat) -> AVAudioPCMBuffer? {
        guard let converter else { return buffer }

        let ratio = format.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 1
        guard let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else { return nil }

        var delivered = false
        var error: NSError?
        converter.convert(to: output, error: &error) { _, status in
            if delivered {
                status.pointee = .noDataNow
                return nil
            }
            delivered = true
            status.pointee = .haveData
            return buffer
        }
        if let error {
            print("[AudioFeeder] Conversion error: \(error)")
            return nil
        }
        return output
    }
}
