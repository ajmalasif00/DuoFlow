//
//  DictationReader.swift
//  SpeechCoach
//
//  Reads saved dictations for the dashboard. The file is opened read-only,
//  so the dashboard can never change what was said.
//

import Foundation
import SQLite3

struct SpokenEntry {
    let id: String
    let date: Date
    let app: String
    let text: String
    var wordCount: Int { text.split(whereSeparator: \.isWhitespace).count }
}

enum DictationReader {
    /// Every saved dictation, oldest first. Empty if there is nothing to read.
    static func all(in file: URL = DataFolder.url.appending(path: "speechcoach.sqlite")) -> [SpokenEntry] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [] }
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open_v2(file.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            print("[Dashboard] Could not open the dictations.")
            return []
        }
        sqlite3_busy_timeout(db, 500)

        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement) }
        let sql = "SELECT id, created_at, source_app_name, raw_text FROM dictations ORDER BY created_at ASC;"
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else {
            print("[Dashboard] Could not read the dictations.")
            return []
        }

        let format = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        func text(_ column: Int32) -> String { sqlite3_column_text(statement, column).map { String(cString: $0) } ?? "" }

        var entries: [SpokenEntry] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            guard let date = try? Date(text(1), strategy: format) else { continue }
            entries.append(SpokenEntry(id: text(0), date: date, app: text(2), text: text(3)))
        }
        return entries
    }
}
