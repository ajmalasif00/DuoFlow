import Charts
import SwiftUI

/// The last 14 days as a tiny line.
struct Sparkline: View {
    let values: [Int]

    var body: some View {
        let low = (values.min() ?? 0) - 2
        let high = (values.max() ?? 100) + 2
        Chart(Array(values.enumerated()), id: \.offset) { day, value in
            LineMark(x: .value("Day", day), y: .value("Score", value))
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.regular, lineCap: .round))
                .foregroundStyle(Theme.Colors.board)
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(.hidden)
        .chartYScale(domain: low...high)
        .frame(width: 110, height: 30)
        .accessibilityHidden(true)
    }
}

#Preview("Sparkline") { PreviewPair { Sparkline(values: [52, 53, 52, 55, 57, 56, 59, 60, 62, 61, 64, 66, 67, 68]) } }
