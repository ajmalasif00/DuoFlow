import SwiftUI

/// Small uppercase card label, e.g. "WHERE YOU ARE".
struct SectionLabel: View {
    let text: String
    var color: Color = Theme.Colors.textTertiary

    init(_ text: String, color: Color = Theme.Colors.textTertiary) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .sectionLabelText()
            .foregroundStyle(color)
            .accessibilityLabel(text)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview("SectionLabel") { PreviewPair { SectionLabel("Where you are") } }
