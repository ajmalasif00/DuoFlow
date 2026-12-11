//
//  Database.swift
//  SpeechCoach
//
//  Saves dictations in ~/SpeechCoach/speechcoach.sqlite, using the
//  SQLite library built into macOS (no third-party package).
//

import Foundation
import SQLite3

/// One saved dictation: a row in the `dictations` table.
struct Dictation: Identifiable {
    let id: UUID
    let createdAt: Date
    let durationMs: Int
    let sourceAppName: String
    let sourceAppBundleID: String
    let locale: String
    /// Exactly what the transcriber returned. Never edited.
    let rawText: String
    let words: [TranscribedWord]
    /// What was actually pasted. Empty if the paste couldn't be sent.
    let pastedText: String?
}

final class Database {
    let url = DataFolder.url.appending(path: "speechcoach.sqlite")
    private var db: OpaquePointer?

    private static let dateFormat = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    /// Tells SQLite to copy text we hand it.
    private static let copyText = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    init() {
        do {
            try FileManager.default.createDirectory(at: DataFolder.url, withIntermediateDirectories: true)
        } catch {
            print("[Database] Could not create \(DataFolder.url.path): \(error)")
        }

        guard sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK else {
            print("[Database] ERROR: could not open \(url.path): \(lastError)")
            db = nil
            return
        }

        let created = sqlite3_exec(db, """
            CREATE TABLE IF NOT EXISTS dictations (
                id                   TEXT PRIMARY KEY,
                created_at           TEXT NOT NULL,
                duration_ms          INTEGER NOT NULL,
                source_app_name      TEXT NOT NULL,
                source_app_bundle_id TEXT NOT NULL,
                locale               TEXT NOT NULL,
                raw_text             TEXT NOT NULL,
                words_json           TEXT NOT NULL,
                pasted_text          TEXT
            );
            """, nil, nil, nil)
        if created != SQLITE_OK {
            print("[Database] ERROR: could not create the dictations table: \(lastError)")
        }
        print("[Database] Using \(url.path)")
    }

    // MARK: Save

    /// Returns true only if the row is safely on disk.
    @discardableResult
    func insert(_ dictation: Dictation) -> Bool {
        let wordsJSON: String
        do {
            wordsJSON = String(decoding: try JSONEncoder().encode(dictation.words), as: UTF8.self)
        } catch {
            print("[Database] ERROR: could not encode words: \(error)")
            return false
        }

        let sql = """
            INSERT INTO dictations
            (id, created_at, duration_ms, source_app_name, source_app_bundle_id, locale, raw_text, words_json, pasted_text)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
            """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else {
            print("[Database] ERROR: could not prepare insert: \(lastError)")
            return false
        }
        defer { sqlite3_finalize(statement) }

        bind(statement, 1, dictation.id.uuidString)
        bind(statement, 2, dictation.createdAt.formatted(Self.dateFormat))
        sqlite3_bind_int64(statement, 3, Int64(dictation.durationMs))
        bind(statement, 4, dictation.sourceAppName)
        bind(statement, 5, dictation.sourceAppBundleID)
        bind(statement, 6, dictation.locale)
        bind(statement, 7, dictation.rawText)
        bind(statement, 8, wordsJSON)
        bind(statement, 9, dictation.pastedText)

        guard sqlite3_step(statement) == SQLITE_DONE else {
            print("[Database] ERROR: could not save dictation: \(lastError)")
            return false
        }
        return true
    }

    /// Records what was pasted, after the paste has been sent.
    func setPastedText(_ text: String, for id: UUID) {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, "UPDATE dictations SET pasted_text = ? WHERE id = ?;", -1, &statement, nil) == SQLITE_OK else {
            print("[Database] ERROR: could not prepare update: \(lastError)")
            return
        }
        defer { sqlite3_finalize(statement) }
        bind(statement, 1, text)
        bind(statement, 2, id.uuidString)
        if sqlite3_step(statement) != SQLITE_DONE {
            print("[Database] ERROR: could not record pasted text: \(lastError)")
        }
    }

    // MARK: Read

    private static let columns = "id, created_at, duration_ms, source_app_name, source_app_bundle_id, locale, raw_text, words_json, pasted_text"

    /// The most recent dictations, newest first.
    func recent(limit: Int = 200) -> [Dictation] {
        let sql = "SELECT \(Self.columns) FROM dictations ORDER BY created_at DESC LIMIT ?;"
        return read(sql) { statement in
            sqlite3_bind_int64(statement, 1, Int64(limit))
        }
    }

    /// Dictations made in a time range, oldest first.
    /// (Dates are stored as UTC text that sorts correctly as text.)
    func dictations(from start: Date, to end: Date) -> [Dictation] {
        let sql = "SELECT \(Self.columns) FROM dictations WHERE created_at >= ? AND created_at < ? ORDER BY created_at ASC;"
        return read(sql) { statement in
            bind(statement, 1, start.formatted(Self.dateFormat))
            bind(statement, 2, end.formatted(Self.dateFormat))
        }
    }

    private func read(_ sql: String, binding: (OpaquePointer?) -> Void) -> [Dictation] {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else {
            print("[Database] ERROR: could not read dictations: \(lastError)")
            return []
        }
        defer { sqlite3_finalize(statement) }
        binding(statement)

        var rows: [Dictation] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            let wordsJSON = text(statement, 7) ?? "[]"
            let words = (try? JSONDecoder().decode([TranscribedWord].self, from: Data(wordsJSON.utf8))) ?? []

            rows.append(Dictation(
                id: UUID(uuidString: text(statement, 0) ?? "") ?? UUID(),
                createdAt: (try? Date(text(statement, 1) ?? "", strategy: Self.dateFormat)) ?? .distantPast,
                durationMs: Int(sqlite3_column_int64(statement, 2)),
                sourceAppName: text(statement, 3) ?? "",
                sourceAppBundleID: text(statement, 4) ?? "",
                locale: text(statement, 5) ?? "",
                rawText: text(statement, 6) ?? "",
                words: words,
                pastedText: text(statement, 8)
            ))
        }
        return rows
    }

    // MARK: Helpers

    private var lastError: String {
        db.map { String(cString: sqlite3_errmsg($0)) } ?? "database not open"
    }

    private func bind(_ statement: OpaquePointer?, _ index: Int32, _ value: String?) {
        if let value {
            sqlite3_bind_text(statement, index, value, -1, Self.copyText)
        } else {
            sqlite3_bind_null(statement, index)
        }
    }

    private func text(_ statement: OpaquePointer?, _ index: Int32) -> String? {
        guard let pointer = sqlite3_column_text(statement, index) else { return nil }
        return String(cString: pointer)
    }
}
