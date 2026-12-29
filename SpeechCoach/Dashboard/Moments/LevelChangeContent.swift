import SwiftUI

/// The old animal turns into the new one.
struct LevelChangeContent: View {
    let from: GrowthLevel
    let to: GrowthLevel
    var size: CGFloat = 160

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasChanged = false

    var body: some View {
        ZStack {
            AnimalBadge(level: from, size: size)
                .scaleEffect(hasChanged && !reduceMotion ? 1.3 : 1)
                .opacity(hasChanged ? 0 : 1)
            AnimalBadge(level: to, size: size)
                .scaleEffect(hasChanged || reduceMotion ? 1 : 0.6)
                .opacity(hasChanged ? 1 : 0)
        }
        .padding(Theme.Space.xs)
        .overlay { Circle().strokeBorder(Theme.Colors.reward, lineWidth: Theme.Stroke.strong) }
        .task {
            // A beat to recognise the old animal first.
            try? await Task.sleep(for: .seconds(0.6))
            withAnimation(Theme.Motion.celebrate(reduceMotion: reduceMotion)) { hasChanged = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(to.animal), level \(to.level)")
    }
}
