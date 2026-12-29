import SwiftUI

struct WeeklyContent: View {
    let snapshot: DashboardSnapshot
    let animal: String
    let owned: Int

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            if !snapshot.areas.isEmpty {
                Card { SpiderChart(areas: weekOverWeek, beforeLabel: "Last week").frame(height: 300) }
            }
            VStack(spacing: Theme.Space.xs) {
                if let upgrade = snapshot.upgrade {
                    Text("Best upgrade: \(upgrade.betterPhrase)").font(Theme.Fonts.phrase)
                }
                if owned > 0 { Text("\(owned) words and phrases are yours") }
                Text("Your \(animal) ran \(daysThisWeek) of 7 days")
                if let pair = snapshot.training {
                    Text("Next week: \(pair.fix.name) and \(pair.grow.name)")
                }
            }
            .font(Theme.Fonts.body)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The same areas, but measured from a week ago instead of from the start.
    private var weekOverWeek: [AreaScore] {
        snapshot.areas.map { score in
            var copy = score
            if score.history.count >= 8 { copy.start = score.history[score.history.count - 8] }
            return copy
        }
    }

    private var daysThisWeek: Int {
        let calendar = Calendar.current
        guard let weekAgo = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: .now)) else { return 0 }
        return Set(snapshot.activeDayDates.filter { $0 >= weekAgo }.map { calendar.startOfDay(for: $0) }).count
    }
}
