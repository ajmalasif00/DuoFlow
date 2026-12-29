//
//  Theme+Styles.swift
//  SpeechCoach
//
//  Written by hand: things the token files can't describe.
//

import SwiftUI

extension Theme {
    /// Dash patterns for dashed lines.
    enum Dash {
        /// Chips and the "when you started" shape.
        static let outline: [CGFloat] = [3, 3]
        /// The path on the Evolution trail.
        static let path: [CGFloat] = [2, 8]
        /// The next animal on the Evolution trail.
        static let upcoming: [CGFloat] = [5, 5]
    }

    /// Apple's own status colours, used in the older windows.
    /// They stay system colours, so they adapt to light, dark and Increase Contrast.
    enum Status {
        /// The mic symbol while listening.
        static let recording = Color.red
        /// Words taken out, in the comparison.
        static let removed = Color.red
        /// Words put in, in the comparison.
        static let added = Color.green
        static let good = Color.green
        static let attention = Color.orange
    }
}

extension Text {
    /// Small uppercase label type: font and letter spacing together.
    func sectionLabelText() -> Text {
        font(Theme.Fonts.sectionLabel).tracking(Theme.Tracking.label)
    }
}
