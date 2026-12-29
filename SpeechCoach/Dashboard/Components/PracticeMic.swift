import SwiftUI

/// Say a sentence aloud and see whether the phrase was in it.
/// Click to start, click again when you've finished.
struct PracticeMic: View {
    /// Identifies this mic, so only one shows as listening.
    let id: String
    /// The phrase the sentence should contain.
    let phrase: String
    var title = "Say it aloud"
    var onPass: () -> Void = {}

    @Environment(PracticeSession.self) private var session

    private var state: PracticeSession.State { session.activeID == id ? session.state : .idle }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.snug) {
            Button {
                session.toggle(id: id, phrase: phrase, onPass: onPass)
            } label: {
                PracticeMicLabel(state: state, title: title)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(state == .checking)

            if state == .listening {
                Text(session.liveText.isEmpty ? "Click again when you've finished." : session.liveText)
                    .font(Theme.Fonts.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onDisappear { session.cancel(id: id) }
    }
}

struct PracticeMicLabel: View {
    let state: PracticeSession.State
    let title: String

    var body: some View {
        HStack(spacing: Theme.Space.xs) {
            Image(systemName: symbol)
                .symbolEffect(.variableColor.iterative, isActive: state == .listening)
            Text(text)
        }
    }

    private var symbol: String {
        switch state {
        case .idle: "mic"
        case .listening: "waveform"
        case .checking: "ellipsis"
        case .passed: "checkmark"
        case .tryAgain: "arrow.clockwise"
        }
    }

    private var text: String {
        switch state {
        case .idle: title
        case .listening: "Listening…"
        case .checking: "One moment…"
        case .passed: "Nice"
        case .tryAgain: "Try once more"
        }
    }
}

#Preview("PracticeMic") {
    PreviewPair {
        ForEach(PracticeSession.State.allCases, id: \.self) { state in
            Button {} label: { PracticeMicLabel(state: state, title: "Say it 3 ways") }
                .buttonStyle(PrimaryButtonStyle())
        }
    }
}
