import SwiftUI

/// Rows inside a card, divided by hairlines.
struct CardList<Item: Identifiable, Row: View>: View {
    let items: [Item]
    @ViewBuilder var row: (Item) -> Row

    var body: some View {
        Card(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { Hairline() }
                    row(item)
                }
            }
        }
    }
}

#Preview("CardList") {
    PreviewPair {
        CardList(items: MockDashboardSource.sampleAreas) { area in
            HStack {
                Text(area.area.name).font(Theme.Fonts.headline)
                Spacer()
                RowChevron()
            }
            .padding(.horizontal, Theme.Space.l)
            .frame(minHeight: 52)
        }
    }
}
