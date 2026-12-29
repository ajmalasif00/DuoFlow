import SwiftUI

struct ProfileRevealContent: View {
    let snapshot: DashboardSnapshot

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            if !snapshot.areas.isEmpty {
                Card {
                    SpiderChart(areas: snapshot.areas).frame(height: 320)
                }
                Text(strengths).font(Theme.Fonts.phrase)
            }
            if !slips.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: Theme.Space.m) {
                        SectionLabel("What to work on")
                        QuoteList(examples: slips)
                    }
                    .multilineTextAlignment(.leading)
                }
            }
            if let pair = snapshot.training {
                Text("We'll fix \(pair.fix.name) and grow \(pair.grow.name) first, because they'll make the biggest difference to how you sound.")
                    .font(Theme.Fonts.body)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var strengths: String {
        let best = snapshot.areas.sorted { $0.now > $1.now }.prefix(2)
        return best.map { "\($0.area.name): \($0.area.strength)." }.joined(separator: "\n")
    }

    /// The lowest aspects that have a real sentence to show, lowest first.
    private var slips: [Example] {
        snapshot.areas.flatMap(\.aspects)
            .filter { $0.status == .training || $0.status == .comingUp }
            .sorted { $0.start < $1.start }
            .compactMap(\.examples.first)
            .prefix(3).map { $0 }
    }
}
