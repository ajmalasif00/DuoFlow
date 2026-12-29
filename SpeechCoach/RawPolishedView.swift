//
//  RawPolishedView.swift
//  SpeechCoach — Step 7: show raw vs polished side by side, with changed words highlighted.
//  Also contains the Polish section for Settings.
//

import SwiftUI

// MARK: - Word diff

enum WordDiff {

    struct Token {
        let text: String   // as displayed, with punctuation
        let key: String    // for comparing: lowercased, no punctuation
    }

    static func tokens(_ s: String) -> [Token] {
        s.split(whereSeparator: \.isWhitespace).map { piece in
            let text = String(piece)
            let key = text.lowercased().trimmingCharacters(in: .punctuationCharacters)
            return Token(text: text, key: key)
        }
    }

    /// Indexes of tokens in `a` and `b` that are part of the longest common word sequence.
    static func common(_ a: [Token], _ b: [Token]) -> (Set<Int>, Set<Int>) {
        let n = a.count, m = b.count
        var dp = Array(repeating: Array(repeating: 0, count: m + 1), count: n + 1)
        if n > 0 && m > 0 {
            for i in stride(from: n - 1, through: 0, by: -1) {
                for j in stride(from: m - 1, through: 0, by: -1) {
                    dp[i][j] = a[i].key == b[j].key
                        ? dp[i + 1][j + 1] + 1
                        : max(dp[i + 1][j], dp[i][j + 1])
                }
            }
        }
        var i = 0, j = 0
        var keepA = Set<Int>(), keepB = Set<Int>()
        while i < n && j < m {
            if a[i].key == b[j].key {
                keepA.insert(i); keepB.insert(j); i += 1; j += 1
            } else if dp[i + 1][j] >= dp[i][j + 1] {
                i += 1
            } else {
                j += 1
            }
        }
        return (keepA, keepB)
    }

    static func highlighted(_ tokens: [Token], keep: Set<Int>, color: Color, strike: Bool) -> AttributedString {
        var out = AttributedString()
        for (index, token) in tokens.enumerated() {
            var piece = AttributedString(token.text)
            if !keep.contains(index) {
                piece.backgroundColor = color.opacity(Theme.Opacity.diffFill)
                if strike { piece.strikethroughStyle = .single }
            }
            out += piece
            if index < tokens.count - 1 { out += AttributedString(" ") }
        }
        return out
    }
}

// MARK: - History detail: raw vs polished

struct RawPolishedView: View {
    let raw: String
    let pasted: String?   // pasted_text from the database (nil/empty = raw was pasted)

    var body: some View {
        let polished = (pasted?.isEmpty == false) ? pasted! : raw
        let wasPolished = polished != raw
        let a = WordDiff.tokens(raw)
        let b = WordDiff.tokens(polished)
        let (keepA, keepB) = WordDiff.common(a, b)

        HStack(alignment: .top, spacing: Theme.Space.s) {
            column(title: "What you said",
                   text: WordDiff.highlighted(a, keep: keepA, color: Theme.Status.removed, strike: true))
            column(title: wasPolished ? "What was pasted" : "What was pasted (unchanged)",
                   text: WordDiff.highlighted(b, keep: keepB, color: Theme.Status.added, strike: false))
        }
    }

    private func column(title: String, text: AttributedString) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Space.cozy)
        .panelBackground()
    }
}

// MARK: - Settings section

struct PolishSettingsSection: View {
    @AppStorage(Polisher.enabledKey) private var enabled = true

    var body: some View {
        Section("Polish") {
            Toggle("Polish before pasting", isOn: $enabled)
            Text(Polisher.shared.statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Fixes grammar on your Mac before pasting. What you actually said is always saved for coaching. Hold Shift when you release the talk key to paste exactly what you said.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview("Raw vs polished") {
    RawPolishedView(
        raw: "She don't like the new design. Yesterday I go to the office and meet the client.",
        pasted: "She doesn't like the new design. Yesterday I went to the office and met the client."
    )
    .padding()
    .frame(width: 560)
}
