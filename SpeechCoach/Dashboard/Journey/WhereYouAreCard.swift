import SwiftUI

struct WhereYouAreCard: View {
    let areas: [AreaScore]
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                SectionLabel("Where you are")
                SpiderChart(areas: areas, training: store.trainingAreas) { navigation.open(.area($0)) }
                    .frame(height: 300)
                Button("Open your profile →") { navigation.show(.profile) }
                    .buttonStyle(QuietButtonStyle())
            }
        }
    }
}
