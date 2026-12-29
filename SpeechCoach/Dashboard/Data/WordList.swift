//
//  WordList.swift
//  SpeechCoach
//
//  Picks the word of the day from WordsOfTheDay.json, by date.
//

import Foundation

enum WordList {
    private struct Entry: Decodable { let word, meaning, example: String }

    private static let byProfession: [String: [Entry]] = {
        guard let url = Bundle.main.url(forResource: "WordsOfTheDay", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let words = try? JSONDecoder().decode([String: [Entry]].self, from: data) else {
            print("[Dashboard] WordsOfTheDay.json could not be read.")
            return [:]
        }
        return words
    }()

    /// Whether there is a list made for this profession. Others share the designers' list for now.
    static func hasOwnList(_ profession: String) -> Bool { byProfession[profession] != nil }

    static func word(for profession: String, on date: Date = .now) -> WordOfDay? {
        guard let words = byProfession[profession] ?? byProfession["Designer"], !words.isEmpty else { return nil }
        let calendar = Calendar.current
        let reference = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1)) ?? .distantPast
        let day = calendar.dateComponents([.day], from: reference, to: calendar.startOfDay(for: date)).day ?? 0
        let entry = words[((day % words.count) + words.count) % words.count]
        return WordOfDay(word: entry.word, meaning: entry.meaning, example: entry.example, usedIn: nil)
    }
}
