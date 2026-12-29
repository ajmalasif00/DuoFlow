import AppKit
import SwiftUI

/// The growth animal in a circle. Uses the drawing from Assets.xcassets/Animals
/// if it exists, otherwise a placeholder, so art can be added without code changes.
struct AnimalBadge: View {
    enum Look { case awake, resting, locked }

    let level: GrowthLevel
    var look: Look = .awake
    var size: CGFloat = 64

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isBobbing = false

    var body: some View {
        ZStack {
            Circle().fill(look == .locked ? Theme.Colors.hairline : Theme.Colors.boardSurface)
            artwork
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottomTrailing) {
            if look == .resting {
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: max(size * 0.2, 10)))
                    .foregroundStyle(Theme.Colors.onRewardFill)
                    .padding(size * 0.05)
                    .background(Theme.Colors.reward, in: .circle)
            }
        }
        .offset(y: isBobbing ? -3 : 0)
        .onAppear {
            // Only the large, awake animal moves.
            guard size >= 160, look == .awake, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: Theme.Durations.breathe).repeatForever(autoreverses: true)) { isBobbing = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    @ViewBuilder private var artwork: some View {
        if let image = NSImage(named: level.assetName) {
            Image(nsImage: image)
                .renderingMode(look == .locked ? .template : .original)
                .resizable()
                .scaledToFit()
                .padding(size * 0.12)
                .foregroundStyle(Theme.Colors.textTertiary)
                .overlay { if look == .locked { questionMark } }
        } else if look == .locked {
            questionMark
        } else {
            VStack(spacing: size * 0.02) {
                Image(systemName: "pawprint.fill").font(.system(size: size * (size < 48 ? 0.45 : 0.26)))
                if size >= 48 {
                    Text("\(level.level)").font(.system(size: size * 0.2, weight: .bold, design: .rounded))
                }
                if size >= 100 {
                    Text(level.animal).font(.system(size: size * 0.09, weight: .medium, design: .serif))
                }
            }
            .foregroundStyle(Theme.Colors.reward)
            .opacity(look == .resting ? 0.7 : 1)
        }
    }

    private var questionMark: some View {
        Text("?").font(.system(size: size * 0.4, weight: .semibold, design: .serif))
            .foregroundStyle(Theme.Colors.textSecondary)
    }

    private var label: String {
        switch look {
        case .awake: "\(level.animal), level \(level.level)"
        case .resting: "\(level.animal), level \(level.level), resting"
        case .locked: "A later animal"
        }
    }
}

#Preview("AnimalBadge") {
    PreviewPair {
        AnimalBadge(level: .number(8), size: 32)
        AnimalBadge(level: .number(8), look: .resting)
        AnimalBadge(level: .number(9), look: .locked)
        AnimalBadge(level: .number(8), size: 160)
    }
}
