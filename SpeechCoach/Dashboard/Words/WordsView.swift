import SwiftUI

struct WordsView: View {
    let snapshot: DashboardSnapshot
    @State private var kind: VocabItem.Kind = .upgrade
    @Environment(DashboardStore.self) private var store

    private var items: [VocabItem] { snapshot.vocabulary.filter { $0.kind == kind } }

    var body: some View {
        ScreenScroll(title: "Words", purpose: "The sharper phrases and new words you're making your own.") {
            if snapshot.vocabulary.isEmpty {
                Card { EmptyState(title: "Your words will collect here.",
                                  detail: "Keep talking as you normally do, and phrases worth sharpening will appear.") }
            } else {
                Text("\(store.ownedCount) \(store.ownedCount == 1 ? "word or phrase is" : "words and phrases are") yours")
                    .font(Theme.Fonts.phrase).foregroundStyle(Theme.Colors.board)
                Picker("Show", selection: $kind) {
                    Text("Upgrades").tag(VocabItem.Kind.upgrade)
                    Text("New words").tag(VocabItem.Kind.newWord)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()

                if items.isEmpty {
                    Card { EmptyState(title: "Nothing here yet.", detail: "Try today's word in a real message.") }
                }
                if kind == .upgrade { section("Up next", .upNext) }
                section("Learning", .learning)
                section("Owned", .owned)
            }
        }
    }

    @ViewBuilder private func section(_ title: String, _ status: VocabItem.Status) -> some View {
        let found = items.filter { $0.status == status }.sorted { $0.count > $1.count }
        let most = found.map(\.count).max() ?? 1
        if !found.isEmpty {
            SectionLabel(title)
            CardList(items: found) { item in
                WordRow(item: item, most: most)
            }
        }
    }
}

private struct WordRow: View {
    let item: VocabItem
    let most: Int
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        Button { navigation.open(.word(item.id)) } label: {
            HStack(spacing: Theme.Space.m) {
                VStack(alignment: .leading, spacing: Theme.Space.tight) {
                    Text(item.better ?? item.text).font(Theme.Fonts.headline)
                    if item.better != nil {
                        Text("instead of “\(item.text)”").font(Theme.Fonts.callout)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    } else if let meaning = item.meaning {
                        Text(meaning).font(Theme.Fonts.callout).foregroundStyle(Theme.Colors.textSecondary)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                detail
                RowChevron()
            }
            .padding(.horizontal, Theme.Space.l)
            .padding(.vertical, Theme.Space.s)
            .frame(minHeight: 56)
        }
        .buttonStyle(CardButtonStyle())
    }

    @ViewBuilder private var detail: some View {
        switch item.status {
        case .upNext:
            HStack(spacing: Theme.Space.xs) {
                ProgressBar(value: Double(item.count) / Double(max(most, 1))).frame(width: 110)
                    .accessibilityHidden(true)
                caption("said \(item.count)×").frame(width: 64, alignment: .trailing)
            }
        case .learning:
            if let recall = item.nextRecall {
                caption("Back on \(recall.formatted(.dateTime.day().month()))")
            } else {
                caption("Not used yet")
            }
        case .owned:
            if let old = item.oldCount, let new = item.newCount {
                caption("\(old) → \(new)")
            } else {
                StateChip(text: "Used \(item.count)×")
            }
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(Theme.Fonts.caption.monospacedDigit()).foregroundStyle(Theme.Colors.textTertiary)
    }
}

#Preview("Words") { DashboardPreview(.evening) { WordsView(snapshot: $0) } }
#Preview("Words, first week") { DashboardPreview(.gettingToKnowYou) { WordsView(snapshot: $0) } }
