import SwiftUI

struct MomentsTodayCard: View {
    let examples: [Example]
    let isQuiet: Bool

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                SectionLabel("Moments from today")
                if isQuiet {
                    EmptyState(title: "No talking today, see you tomorrow.")
                } else if examples.isEmpty {
                    EmptyState(title: "A smooth day.", detail: "Nothing stood out to work on today.")
                } else {
                    QuoteList(examples: Array(examples.prefix(2)))
                }
            }
        }
    }
}
