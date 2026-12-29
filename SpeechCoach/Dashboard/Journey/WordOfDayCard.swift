import SwiftUI

struct WordOfDayCard: View {
    let word: WordOfDay
    let profession: String

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                SectionLabel(label)
                Text(word.word).font(Theme.Fonts.display).foregroundStyle(Theme.Colors.board)
                    .textSelection(.enabled)
                Text(word.meaning).font(Theme.Fonts.body)
                Text("“\(word.example)”").font(Theme.Fonts.quote).foregroundStyle(Theme.Colors.textSecondary)
                if let app = word.usedIn {
                    StateChip(text: "Used it in \(app)")
                } else {
                    StateChip(text: "Not used yet · bonus if you do", style: .pending)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Only names the profession when the words were really chosen for it.
    private var label: String {
        WordList.hasOwnList(profession) ? "Word of the day · for \(profession.lowercased())s" : "Word of the day"
    }
}
