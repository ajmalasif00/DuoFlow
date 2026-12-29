import SwiftUI

/// The user's English across 8 areas: a dashed "before" shape and a filled "now" shape.
struct SpiderChart: View {
    let areas: [AreaScore]
    var training: [Area: FocusKind] = [:]
    var beforeLabel = "When you started"
    var onSelect: ((Area) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: Double = 0
    @State private var hovered: Area?

    var body: some View {
        VStack(spacing: Theme.Space.s) {
            GeometryReader { geometry in
                chart(Geometry(size: geometry.size, count: areas.count))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Your English")
            .accessibilityValue(spokenValue)
            .accessibilityActions {
                if let onSelect {
                    ForEach(areas) { score in Button("Open \(score.area.name)") { onSelect(score.area) } }
                }
            }
            legend
        }
        .onAppear {
            withAnimation(reduceMotion ? .easeInOut(duration: Theme.Durations.fade) : .easeOut(duration: Theme.Durations.draw)) { grown = 1 }
        }
    }

    // MARK: Drawing

    private func chart(_ g: Geometry) -> some View {
        let start = areas.map { Double($0.start) }
        let now = areas.map { Double($0.now) }
        let shape = SpiderShape(from: reduceMotion ? now : start, to: now, progress: grown, center: g.center, radius: g.radius)

        return ZStack {
            Path { path in
                for ring in [25.0, 50, 75, 100] {
                    path.addLines(areas.indices.map { g.point($0, ring) })
                    path.closeSubpath()
                }
                for index in areas.indices {
                    path.move(to: g.center)
                    path.addLine(to: g.point(index, 100))
                }
            }
            .stroke(Theme.Colors.hairline)

            SpiderShape(from: start, to: start, progress: 1, center: g.center, radius: g.radius)
                .stroke(Theme.Colors.started, style: StrokeStyle(lineWidth: Theme.Stroke.medium, dash: Theme.Dash.outline))

            Group {
                shape.fill(Theme.Colors.board.opacity(Theme.Opacity.chartFill))
                shape.stroke(Theme.Colors.board, style: StrokeStyle(lineWidth: Theme.Stroke.regular, lineJoin: .round))
                ForEach(Array(areas.enumerated()), id: \.element.id) { index, score in
                    if training[score.area] != nil {
                        Circle().fill(Theme.Colors.board).frame(width: 5, height: 5)
                            .position(g.point(index, now[index]))
                            .opacity(grown)
                    }
                }
            }
            .opacity(reduceMotion ? grown : 1)

            ForEach(Array(areas.enumerated()), id: \.element.id) { index, score in
                label(score.area, g.label(index))
            }

            if let hovered, let index = areas.firstIndex(where: { $0.area == hovered }) {
                tooltip(areas[index]).position(g.point(index, 55))
            }
        }
        .contentShape(.rect)
        .onContinuousHover { phase in
            if case .active(let location) = phase { hovered = g.nearestAxis(to: location).map { areas[$0].area } }
            else { hovered = nil }
        }
        .gesture(SpatialTapGesture().onEnded { tap in
            if let index = g.nearestAxis(to: tap.location) { onSelect?(areas[index].area) }
        }, isEnabled: onSelect != nil)
    }

    private func label(_ area: Area, _ place: Geometry.Label) -> some View {
        let kind = training[area]
        // Long names break onto two lines so they never reach the chart.
        let name = switch area {
        case .politeness: "Politeness\nand tone"
        case .globalEnglish: "Global\nEnglish"
        default: area.name
        }
        return Text(name + (kind.map { " · \($0.name.lowercased())" } ?? ""))
            .font(Theme.Fonts.caption.weight(kind == nil ? .regular : .semibold))
            .foregroundStyle(kind == nil ? Theme.Colors.textSecondary : Theme.Colors.board)
            .multilineTextAlignment(place.textAlignment)
            .fixedSize()
            .frame(width: Geometry.labelWidth, height: Geometry.labelHeight, alignment: place.alignment)
            .position(place.center)
    }

    private func tooltip(_ score: AreaScore) -> some View {
        Text("\(score.area.name) · \(score.start) → \(score.now)")
            .font(Theme.Fonts.caption.weight(.medium))
            .foregroundStyle(Theme.Colors.textPrimary)
            .padding(.horizontal, Theme.Space.xs)
            .padding(.vertical, Theme.Space.chip)
            .background(Theme.Colors.card, in: .capsule(style: .circular))
            .overlay { Capsule(style: .circular).strokeBorder(Theme.Colors.hairline) }
            .fixedSize()
            .allowsHitTesting(false)
    }

    private var legend: some View {
        HStack(spacing: Theme.Space.m) {
            HStack(spacing: Theme.Space.snug) {
                Path { $0.move(to: CGPoint(x: 0, y: 1)); $0.addLine(to: CGPoint(x: 18, y: 1)) }
                    .stroke(Theme.Colors.started, style: StrokeStyle(lineWidth: Theme.Stroke.medium, dash: Theme.Dash.outline))
                    .frame(width: 18, height: 2)
                Text(beforeLabel)
            }
            HStack(spacing: Theme.Space.snug) {
                RoundedRectangle(cornerRadius: Theme.Radius.swatch).fill(Theme.Colors.board).frame(width: 10, height: 10)
                Text("Now")
            }
        }
        .font(Theme.Fonts.caption)
        .foregroundStyle(Theme.Colors.textTertiary)
        .accessibilityHidden(true)
    }

    private var spokenValue: String {
        areas.map { score in
            let change = score.now - score.start
            let direction = change > 0 ? ", up from \(score.start)" : change < 0 ? ", it was \(score.start)" : ""
            return "\(score.area.name) \(score.now)\(direction)"
        }.joined(separator: ". ")
    }

    // MARK: Geometry

    private struct Geometry {
        struct Label { let center: CGPoint; let alignment: Alignment; let textAlignment: TextAlignment }

        static let labelWidth: CGFloat = 96
        static let labelHeight: CGFloat = 32
        static let gap: CGFloat = 16

        let center: CGPoint
        let radius: CGFloat
        let count: Int

        init(size: CGSize, count: Int) {
            self.count = max(count, 1)
            center = CGPoint(x: size.width / 2, y: size.height / 2)
            // Room for the labels on every side. Diagonal labels start closer to the middle.
            let side = size.width / 2 - Self.gap - 78
            let diagonal = (size.width / 2 - 94) / 0.707 - Self.gap
            let vertical = size.height / 2 - Self.gap - 18
            radius = max(min(side, diagonal, vertical), 30)
        }

        private func direction(_ index: Int) -> CGPoint {
            let angle = Double(index) / Double(count) * 2 * .pi - .pi / 2
            return CGPoint(x: cos(angle), y: sin(angle))
        }

        func point(_ index: Int, _ value: Double) -> CGPoint {
            let d = direction(index), r = radius * value / 100
            return CGPoint(x: center.x + d.x * r, y: center.y + d.y * r)
        }

        func label(_ index: Int) -> Label {
            let d = direction(index), r = radius + Self.gap
            let anchor = CGPoint(x: center.x + d.x * r, y: center.y + d.y * r)
            if abs(d.x) < 0.1 { return Label(center: anchor, alignment: .center, textAlignment: .center) }
            let side: CGFloat = d.x > 0 ? 1 : -1
            return Label(center: CGPoint(x: anchor.x + side * Self.labelWidth / 2, y: anchor.y),
                         alignment: side > 0 ? .leading : .trailing,
                         textAlignment: side > 0 ? .leading : .trailing)
        }

        func nearestAxis(to location: CGPoint) -> Int? {
            let dx = location.x - center.x, dy = location.y - center.y
            guard hypot(dx, dy) > 8 else { return nil }
            let turn = (atan2(dy, dx) + .pi / 2) / (2 * .pi) * Double(count)
            return (Int(turn.rounded()) + count) % count
        }
    }
}

/// A closed shape through one point per axis, animating between two sets of values.
private struct SpiderShape: Shape {
    let from, to: [Double]
    var progress: Double
    let center: CGPoint
    let radius: CGFloat

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addLines(to.indices.map { index in
                let value = from[index] + (to[index] - from[index]) * progress
                let angle = Double(index) / Double(to.count) * 2 * .pi - .pi / 2
                return CGPoint(x: center.x + cos(angle) * radius * value / 100,
                               y: center.y + sin(angle) * radius * value / 100)
            })
            path.closeSubpath()
        }
    }
}

#Preview("SpiderChart") {
    PreviewPair {
        SpiderChart(areas: MockDashboardSource.sampleAreas, training: [.grammar: .fix, .politeness: .grow])
            .frame(width: 440, height: 340)
    }
}
