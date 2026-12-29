//
//  AspectGuide.swift
//  SpeechCoach
//
//  The short lesson behind each aspect: what it is, the rule, and lines to practise.
//

import Foundation

struct AspectGuide {
    struct Line: Identifiable {
        let text: String
        /// The part that practice listens for.
        let key: String
        var id: String { text }
        init(_ text: String, _ key: String) { self.text = text; self.key = key }
    }

    let name: String
    let what: String
    let rule: String
    let lines: [Line]

    static func guide(_ id: String) -> AspectGuide? { all[id] }

    private static let all: [String: AspectGuide] = [
        "past_tense": .init(name: "tense", what: "Showing when something happened.",
            rule: "If it's finished, use the past form: go → went, meet → met.",
            lines: [.init("Yesterday I went to the office and met the client.", "went met"), .init("We finished the first draft last week.", "finished last week")]),
        "articles": .init(name: "a / an / the", what: "The small words before a thing.",
            rule: "Use “a” or “an” the first time you mention one thing, and “the” when you both know which one.",
            lines: [.init("I bought a new laptop. The laptop arrives on Monday.", "new laptop arrives"), .init("We have an idea for the home screen.", "idea home screen")]),
        "agreement": .init(name: "he / she + verb", what: "Matching the verb to the person.",
            rule: "With he, she or it, add an “s”: she likes, it works. “Don't” becomes “doesn't”.",
            lines: [.init("She doesn't like the new design.", "she doesn't like"), .init("It works on every screen.", "it works")]),
        "plurals": .init(name: "plurals", what: "Showing there is more than one.",
            rule: "After a number, “many” or “some”, add an “s”: three meetings.",
            lines: [.init("I have three meetings today.", "three meetings"), .init("We tested many versions.", "many versions")]),
        "prepositions": .init(name: "small linking words", what: "Little words like in, on, at and about.",
            rule: "Learn them together with the verb: discuss something, reply to someone, wait for something.",
            lines: [.init("We discussed the pricing.", "discussed pricing"), .init("I'm waiting for the final file.", "waiting final file")]),
        "word_range": .init(name: "range", what: "How many different words you use.",
            rule: "When you reach for the same word again, try one other option.",
            lines: [.init("The layout is clear, and the colours are calm.", "clear calm")]),
        "precise_words": .init(name: "precise words", what: "Naming the exact thing you mean.",
            rule: "Swap “thing”, “issue” and “changes” for what they really are.",
            lines: [.init("Please update the header on the pricing page.", "update header pricing page")]),
        "collocations": .init(name: "natural word pairs", what: "Words that usually go together.",
            rule: "Learn the pair, not the single word: make a mistake, take a break.",
            lines: [.init("I made a mistake in the file.", "made mistake")]),
        "phrasal_verbs": .init(name: "phrasal verbs", what: "A verb plus a small word, such as “pick up”.",
            rule: "The small word changes the meaning, so keep both together.",
            lines: [.init("Can you fill in the form?", "fill form"), .init("I'll pick up the printouts.", "pick up printouts")]),
        "sharper_phrasing": .init(name: "sharper phrasing", what: "One strong phrase in place of several weak ones.",
            rule: "Look for the single verb inside a long phrase: “make it more easy” → “simplify”.",
            lines: [.init("Let's simplify the first screen.", "simplify first screen")]),
        "more_with_less": .init(name: "saying more with less", what: "The same idea in fewer words.",
            rule: "Say it, then drop every word the sentence can live without.",
            lines: [.init("The test went well. Two small fixes remain.", "two small fixes")]),
        "clear_asks": .init(name: "clear requests", what: "Asking so people know exactly what to do.",
            rule: "Say who, what and by when.",
            lines: [.init("Could you review the home page by four?", "review home page four")]),
        "concise": .init(name: "getting to the point", what: "Putting the main idea first.",
            rule: "Start with the answer or the ask, then give the reason.",
            lines: [.init("We need one more day, because the copy changed.", "need one more day")]),
        "linking_ideas": .init(name: "connecting ideas", what: "Showing how two ideas fit together.",
            rule: "Join them with because, but, so or although.",
            lines: [.init("The client liked it, but we need to change the colour.", "liked but change colour")]),
        "sentence_range": .init(name: "varied sentences", what: "Mixing short and longer sentences.",
            rule: "After two short sentences, try one that uses “which”, “when” or “if”.",
            lines: [.init("If we move the button, the page feels lighter.", "if move button")]),
        "softening": .init(name: "softening requests", what: "Asking in a way that is easy to say yes to.",
            rule: "Start with “Could you” or “Would you mind”, and make it a question.",
            lines: [.init("Could you send me the file today?", "could send file"), .init("Would you mind taking a quick look?", "would mind taking look")]),
        "right_tone": .init(name: "right tone for the person", what: "Choosing how formal to be.",
            rule: "Friendly with your team, a little more complete with clients.",
            lines: [.init("Thanks for your patience. Here's the updated version.", "thanks patience updated version")]),
        "not_blunt": .init(name: "not too blunt or stiff", what: "Direct, and still warm.",
            rule: "Add a reason or a thank-you, and skip very formal phrases.",
            lines: [.init("I'd suggest a smaller logo, so the headline stands out.", "suggest smaller logo")]),
        "pace": .init(name: "pace", what: "How fast you speak.",
            rule: "A comfortable pace is about 120 to 160 words a minute.",
            lines: [.init("Let me walk you through the three main changes.", "walk three main changes")]),
        "pauses": .init(name: "pauses", what: "The gaps between your words.",
            rule: "Pause at the end of an idea, not in the middle of one.",
            lines: [.init("First the problem, then the solution.", "first problem then solution")]),
        "repeats": .init(name: "repeats", what: "Saying the same word twice in a row.",
            rule: "If you need a moment to think, stay silent for a beat.",
            lines: [.init("I think the second option is stronger.", "second option stronger")]),
        "global_phrases": .init(name: "phrases international clients understand", what: "Choosing words that travel well.",
            rule: "Regional phrases are fine at home. With clients abroad, pick the version everyone knows.",
            lines: [.init("Could you please handle this?", "could please handle"), .init("Let's move the meeting earlier.", "move meeting earlier")]),
    ]
}
