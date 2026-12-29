import SwiftUI

/// Two cards side by side at equal height, or stacked when there isn't room.
/// A single card takes the full width.
struct TwoColumnRow: Layout {
    var minimum: CGFloat = 380
    var spacing: CGFloat = Theme.Space.l

    private func isSideBySide(_ width: CGFloat, _ count: Int) -> Bool {
        count == 2 && width >= minimum * 2 + spacing
    }

    private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        if isSideBySide(width, subviews.count) {
            let column = (width - spacing) / 2
            let height = subviews.map { $0.sizeThatFits(.init(width: column, height: nil)).height }.max() ?? 0
            return [CGRect(x: 0, y: 0, width: column, height: height),
                    CGRect(x: column + spacing, y: 0, width: column, height: height)]
        }
        var y: CGFloat = 0
        return subviews.map { subview in
            let height = subview.sizeThatFits(.init(width: width, height: nil)).height
            defer { y += height + spacing }
            return CGRect(x: 0, y: y, width: width, height: height)
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: minimum, height: 0)).width
        return CGSize(width: width, height: frames(width: width, subviews: subviews).map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, frames(width: bounds.width, subviews: subviews)) {
            subview.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                          proposal: ProposedViewSize(frame.size))
        }
    }
}
