import SwiftUI

/// A 1 pt divider in the hairline colour.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Theme.Colors.hairline).frame(height: Theme.Stroke.thin)
    }
}

#Preview("Hairline") { PreviewPair { Hairline() } }
