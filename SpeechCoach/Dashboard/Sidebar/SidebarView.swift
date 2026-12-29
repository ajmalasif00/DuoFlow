import SwiftUI

struct SidebarView: View {
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation
    @Environment(\.openWindow) private var openWindow
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.xxs) {
            Text("DuoFlow")
                .font(Theme.Fonts.appName)
                .padding(.horizontal, Theme.Space.s)
                .padding(.bottom, Theme.Space.m)
                .accessibilityAddTraits(.isHeader)

            sections
            Spacer(minLength: Theme.Space.l)
            animal
            Button { openWindow(id: WindowID.settings) } label: {
                Label("Settings", systemImage: "gearshape")
                    .font(Theme.Fonts.body)
                    .padding(.horizontal, Theme.Space.s)
                    .frame(maxWidth: .infinity, minHeight: Theme.hitArea, alignment: .leading)
            }
            .buttonStyle(CardButtonStyle())
        }
        .foregroundStyle(Theme.Colors.reward)
        .padding(.horizontal, Theme.Space.s)
        .padding(.vertical, Theme.Space.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.Colors.boardSurface, ignoresSafeAreaEdges: .all)
    }

    // One focus stop: the arrow keys move between the sections.
    private var sections: some View {
        VStack(spacing: Theme.Space.xxs) {
            ForEach(DashboardSection.allCases) { section in
                let isSelected = navigation.section == section
                Button { navigation.show(section) } label: {
                    Label(section.name, systemImage: section.symbol)
                        .font(isSelected ? Theme.Fonts.headline : Theme.Fonts.body)
                        .foregroundStyle(isSelected ? Theme.Colors.onRewardFill : Theme.Colors.reward)
                        .padding(.horizontal, Theme.Space.s)
                        .frame(maxWidth: .infinity, minHeight: Theme.hitArea, alignment: .leading)
                        .background { if isSelected { Capsule(style: .circular).fill(Theme.Colors.reward) } }
                        .overlay {
                            if isSelected && isFocused {
                                Capsule(style: .circular).strokeBorder(Theme.Colors.reward, lineWidth: Theme.Stroke.regular).padding(-Theme.Space.xxs)
                            }
                        }
                }
                .buttonStyle(CardButtonStyle())
                .focusable(false)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onMoveCommand { direction in
            if direction == .up { navigation.move(by: -1) }
            if direction == .down { navigation.move(by: 1) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sections")
    }

    private var animal: some View {
        Button { navigation.open(.trail) } label: {
            HStack(spacing: Theme.Space.s) {
                AnimalBadge(level: store.growth.current, look: store.growth.isAwake ? .awake : .resting, size: 32)
                    .overlay { Circle().strokeBorder(Theme.Colors.reward.opacity(Theme.Opacity.muted)) }
                VStack(alignment: .leading, spacing: Theme.Space.tight) {
                    Text("Level \(store.growth.current.level) · \(store.growth.current.animal)")
                        .font(Theme.Fonts.callout.weight(.semibold))
                    Text(streakLine).font(Theme.Fonts.caption)
                }
            }
            .padding(.horizontal, Theme.Space.s)
            .padding(.vertical, Theme.Space.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.hitArea, alignment: .leading)
        }
        .buttonStyle(CardButtonStyle())
        .accessibilityHint("Opens the Evolution trail")
    }

    private var streakLine: String {
        let streak = store.snapshot?.streakDays ?? 0
        if !store.growth.isAwake { return "Resting" }
        return streak > 0 ? "\(streak)-day streak" : "Ready when you are"
    }
}
