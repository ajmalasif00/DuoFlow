//
//  Exporter.swift
//  SpeechCoach
//
//  "Export Today": writes today's dictations to
//  ~/SpeechCoach/speech-engine/inbox/YYYY-MM-DD.json for the coaching engine,
//  in the shape of speech-engine/examples/sample-inbox.json.
//

import AppKit

enum Exporter {
    static var inboxURL: URL {
        DataFolder.url.appending(path: "speech-engine/inbox", directoryHint: .isDirectory)
    }

    /// Writes the file (replacing an earlier export from today) and returns its location.
    static func exportToday(from database: Database) throws -> (url: URL, count: Int) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        let dictations = database.dictations(from: start, to: end)

        // Your Mac's local date (not UTC), e.g. 2026-12-12
        let day = start.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let data = try encoder.encode(ExportedDay(date: day, dictations: dictations.map(ExportedDictation.init)))

        try FileManager.default.createDirectory(at: inboxURL, withIntermediateDirectories: true)
        let url = inboxURL.appending(path: day + ".json")
        try data.write(to: url, options: .atomic)
        return (url, dictations.count)
    }
}

/// The whole file: { "date": "YYYY-MM-DD", "dictations": [ … ] }
nonisolated private struct ExportedDay: Encodable {
    let date: String
    let dictations: [ExportedDictation]
}

/// One dictation as it appears in the export file.
/// Same fields as the database. `words_json` is a real JSON array
/// instead of a string of JSON, and `created_at` is in local time
/// with its offset (e.g. 2026-12-12T10:14:03+05:30).
nonisolated private struct ExportedDictation: Encodable {
    let id: String
    let created_at: String
    let duration_ms: Int
    let source_app_name: String
    let source_app_bundle_id: String
    let locale: String
    let raw_text: String
    let pasted_text: String?
    let words_json: [TranscribedWord]

    private static let localTime = Date.ISO8601FormatStyle(timeSeparator: .colon, timeZoneSeparator: .colon, timeZone: .current)

    init(_ d: Dictation) {
        id = d.id.uuidString
        created_at = d.createdAt.formatted(Self.localTime)
        duration_ms = d.durationMs
        source_app_name = d.sourceAppName
        source_app_bundle_id = d.sourceAppBundleID
        locale = d.locale
        raw_text = d.rawText
        pasted_text = d.pastedText
        words_json = d.words
    }

    /// Writes `pasted_text` as null instead of leaving it out.
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(created_at, forKey: .created_at)
        try c.encode(duration_ms, forKey: .duration_ms)
        try c.encode(source_app_name, forKey: .source_app_name)
        try c.encode(source_app_bundle_id, forKey: .source_app_bundle_id)
        try c.encode(locale, forKey: .locale)
        try c.encode(raw_text, forKey: .raw_text)
        try c.encode(pasted_text, forKey: .pasted_text)
        try c.encode(words_json, forKey: .words_json)
    }

    private enum CodingKeys: String, CodingKey {
        case id, created_at, duration_ms, source_app_name, source_app_bundle_id, locale, raw_text, pasted_text, words_json
    }
}
