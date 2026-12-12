//
//  HistoryView.swift
//  SpeechCoach
//
//  The verbatim-test tool: recent dictations on the left, and the
//  selected one's raw text and words (with confidence) on the right.
//

import SwiftUI

struct HistoryView: View {
    @Environment(AppState.self) private var appState
    @State private var selection: Dictation.ID?

    var body: some View {
        NavigationSplitView {
            List(appState.history, selection: $selection) { dictation in
                HistoryRow(dictation: dictation)
            }
            .overlay {
                if appState.history.isEmpty {
                    ContentUnavailableView(
                        "No Dictations Yet",
                        systemImage: "mic",
                        description: Text("Hold Right Option, speak, and release.")
                    )
                }
            }
            .navigationSplitViewColumnWidth(min: 240, ideal: 300)
        } detail: {
            if let dictation = appState.history.first(where: { $0.id == selection }) {
                DictationDetail(dictation: dictation)
            } else {
                ContentUnavailableView("Select a Dictation", systemImage: "text.bubble")
            }
        }
        .frame(minWidth: 760, minHeight: 460)
        .onAppear {
            appState.reloadHistory()
        }
    }
}

private struct HistoryRow: View {
    let dictation: Dictation

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(dictation.sourceAppName)
                    .font(.headline)
                Spacer()
                Text(dictation.createdAt, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(dictation.rawText)
                .lineLimit(2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 3)
    }
}

private struct DictationDetail: View {
    let dictation: Dictation

    private var pastedStatus: String {
        switch dictation.pastedText {
        case nil: "Not pasted"
        case dictation.rawText: "Pasted exactly as transcribed"
        case _?: "Pasted a polished version (compare below)"
        }
    }

    private var lowConfidenceCount: Int {
        dictation.words.filter(\.isLowConfidence).count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Where and when
                Text("\(dictation.sourceAppName) · \(dictation.createdAt.formatted(date: .abbreviated, time: .standard)) · held \(dictation.durationMs) ms · \(dictation.locale)")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                // The raw transcript, exactly as returned
                VStack(alignment: .leading, spacing: 8) {
                    Text("Raw transcript").font(.headline)
                    Text(dictation.rawText)
                        .font(.title3)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Label(pastedStatus, systemImage: dictation.pastedText == nil ? "xmark.circle" : "checkmark.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // What you said vs what was pasted, changes highlighted
                RawPolishedView(raw: dictation.rawText, pasted: dictation.pastedText)

                // Each word with its confidence
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Words").font(.headline)
                        Spacer()
                        let threshold = TranscribedWord.lowConfidenceThreshold.formatted()
                        Text(lowConfidenceCount == 0
                             ? "No words under \(threshold) confidence"
                             : "\(lowConfidenceCount) highlighted: confidence under \(threshold)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    FlowLayout(spacing: 6) {
                        ForEach(Array(dictation.words.enumerated()), id: \.offset) { _, word in
                            WordChip(word: word)
                        }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct WordChip: View {
    let word: TranscribedWord

    private var isLow: Bool { word.isLowConfidence }

    var body: some View {
        VStack(spacing: 2) {
            Text(word.word)
            Text(word.confidence.map { String(format: "%.2f", $0) } ?? "–")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(isLow ? .orange : .secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isLow ? Color.orange.opacity(0.18) : Color.secondary.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 6))
        .overlay {
            if isLow {
                RoundedRectangle(cornerRadius: 6).strokeBorder(.orange.opacity(0.6))
            }
        }
        .help(timingText)
    }

    private var timingText: String {
        guard let start = word.startMs, let end = word.endMs else { return "No timing" }
        return "\(start)–\(end) ms"
    }
}

/// Lays chips out left to right, wrapping onto new lines like text.
private struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(maxWidth: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let positions = arrange(maxWidth: bounds.width, subviews: subviews).positions
        for (subview, position) in zip(subviews, positions) {
            subview.place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(maxWidth: CGFloat, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return (positions, CGSize(width: widest, height: y + rowHeight))
    }
}
