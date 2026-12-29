import SwiftUI

struct AspectAchievedContent: View {
    let snapshot: DashboardSnapshot
    let aspectID: String?

    private var example: Example? {
        snapshot.areas.flatMap(\.aspects).first { $0.id == aspectID }?.examples.first
    }

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            if let example {
                HStack(alignment: .top, spacing: Theme.Space.xl) {
                    sentence("Then", example.said)
                    sentence("Now", example.better)
                }
            }
            if !snapshot.areas.isEmpty {
                Card { SpiderChart(areas: snapshot.areas).frame(height: 300) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func sentence(_ label: String, _ text: String) -> some View {
        VStack(spacing: Theme.Space.xxs) {
            SectionLabel(label, color: Theme.Colors.reward)
            Text("“\(text)”").font(Theme.Fonts.quote)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}
