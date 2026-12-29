//
//  Theme+Motion.swift
//  SpeechCoach
//
//  Written by hand: animations can't be generated from tokens.
//  The durations come from tokens/semantic.tokens.json.
//

import SwiftUI

extension Theme {
    enum Motion {
        /// State changes. A plain cross-fade when Reduce Motion is on.
        static func change(reduceMotion: Bool) -> Animation {
            reduceMotion ? .easeInOut(duration: Theme.Durations.fade) : .spring(duration: Theme.Durations.change)
        }
        static func celebrate(reduceMotion: Bool) -> Animation {
            reduceMotion ? .easeInOut(duration: Theme.Durations.celebrateFade) : .spring(duration: Theme.Durations.celebrate)
        }
    }
}
