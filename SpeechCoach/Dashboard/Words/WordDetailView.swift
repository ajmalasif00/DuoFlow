import SwiftUI

struct WordDetailView: View {
    let id: String
    @Environment(DashboardStore.self) private var store

    private var item: VocabItem? { store.snapshot?.vocabulary.first { $0.id == id } }
    private var upgrade: Upgrade? { store.snapshot?.upgrade.flatMap { $0.id == id ? $0 : nil } }

    var body: some View {
        let phrase = item?.better ?? upgrade?.betterPhrase ?? item?.text
        ScreenScroll {
            if let phrase {
                VStack(alignment: .leading, spacing: Theme.Space.xs) {
                    Text(phrase).font(Theme.Fonts.display).foregroundStyle(Theme.Colors.board)
                        .textSelection(.enabled)
                        .accessibilityAddTraits(.isHeader)
                    if let meaning = item?.meaning { Text(meaning).font(Theme.Fonts.body) }
                    if let old = item?.better == nil ? upgrade?.yourPhrase : item?.text {
                        Text("Instead of “\(old)”").font(Theme.Fonts.quote).foregroundStyle(Theme.Colors.textSecondary)
                    }
                }
                .foregroundStyle(Theme.Colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

                PracticeMic(id: "word-\(id)", phrase: phrase) {
                    if upgrade != nil { store.recordPractice(id) }
                }
                if let contexts = item?.contexts, !contexts.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: Theme.Space.m) {
                            SectionLabel("In your own words")
                            QuoteList(examples: contexts)
                        }
                    }
                }
                if let suggestions = upgrade?.suggestions, !suggestions.isEmpty {
                    sentences("Ways to say it", suggestions)
                }
                if let used = item?.usedSentences ?? upgrade?.usedSentence.map({ [$0] }), !used.isEmpty {
                    sentences("Where you've used it", used)
                } else {
                    Card { EmptyState(title: "Waiting for its first real sentence.", detail: "Use it at work and it will show up here.") }
                }
            } else {
                Card { EmptyState(title: "Nothing here yet.") }
            }
        }
    }

    private func sentences(_ title: String, _ lines: [String]) -> some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                SectionLabel(title)
                ForEach(lines, id: \.self) { Text("“\($0)”").font(Theme.Fonts.quote) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview("Word detail") { DashboardPreview(.evening) { _ in WordDetailView(id: "errand") } }
