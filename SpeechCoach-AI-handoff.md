# SpeechCoach: full project context for an AI assistant

Read all of this before replying. It describes a working prototype as of 16 December 2026, taken from its source code, engine files and git history. "Built" means the code exists. "Not built" means it is only an idea. Don't assume anything beyond this document; ask if something is missing.

## 1. The product

SpeechCoach is a personal macOS menu bar app that does two jobs:

1. **Dictation:** hold a key, speak, release. The text is transcribed on the Mac, its grammar is polished, and it is pasted at the cursor in any app.
2. **English coaching:** the app keeps what the user *actually* said, mistakes included. An AI coach reviews it each evening and teaches one speaking skill at a time.

**Core idea:** polished text helps the user look good today. The raw text helps them become a better speaker. The raw transcript is the most important data and must never be corrected, cleaned or lost.

**User:** one person, a product (UI/UX) designer in Kerala, India, who speaks English at work every day as a second language and works with international clients. It runs only on their own Mac. There are no accounts and no app cloud.

## 2. How to work with the user

- They are a designer, not a Swift engineer. Use plain language and explain any technical term.
- Work in small steps. After each one, make sure it compiles, then say what changed and how to test it.
- Ask before adding any third-party package, and explain why it is needed. There are none today.
- Keep code simple and readable. This is a prototype.
- If an Apple API behaves differently than expected, stop and say so. Don't work around it silently.

## 3. Status

| Part | Status |
|---|---|
| Phase 1: dictation, saving, pasting, History, export | Built |
| Step 7: on-device polish before paste | Built |
| Phase 2a: coaching engine (rules, schema, progress files) | Written; no review result recorded yet |
| Phase 2b: automatic evening review and Recap window | Built; no successful review recorded yet |
| Designed UI | Not started. Current screens are plain, functional SwiftUI |

**Current data:** 27 saved dictations, all from 11–12 December 2026. No feedback files exist, and the journey is at diagnosis, 0 days and 0 words.

**Likely reason there is no feedback:** 13 and 14 December had no dictations, so the app skipped the review as designed. On first launch, the app also deliberately waits until the next day before starting automatic reviews. This is not evidence of a crash, but the full review flow is still unproven.

## 4. What happens during a dictation

1. The user holds **Right Option** (alternative: ⌥Space). The app records which app is in front.
2. A small floating pill at the top centre of the screen shows live text. It never takes focus or clicks.
3. Apple's SpeechAnalyzer/SpeechTranscriber transcribes on the Mac, with timing and confidence for each word. Audio stays in memory and is never saved.
4. On release, the final text is taken. Holds under 0.3 seconds are ignored as accidental.
5. The **raw text is saved first**, so a failed paste never loses it.
6. Apple's on-device language model polishes a copy: grammar, punctuation, repeated words, fillers and self-corrections. It keeps the user's voice and Indian English phrases.
7. The result is pasted using the clipboard and ⌘V. The old clipboard is restored after 1 second. A leading space is added when the text would stick to the previous word.

**Raw text is pasted instead when:** Shift is held on release, polish is off, there are fewer than 3 words, the model is unavailable or errors, polishing takes over 2 seconds, or a safety check finds the result changed too much (length outside 60–150% of the original, or under 60% of its words were the user's).

**App states:** idle → listening → transcribing → polishing → idle.

## 5. Current UI

| Surface | What it contains |
|---|---|
| **Menu bar** | Icon per state. Menu: status, last transcript, Open History, Show Recap, Review Today Now, Export Today, Open Data Folder, Pause Saving, Permissions/Finish Setup, Settings, Quit |
| **Live pill** | State icon and one line of live text, in a glass capsule |
| **Setup** | Microphone, Speech Recognition and Accessibility, each with an explanation and a Grant button |
| **History** | Up to 200 recent dictations. Detail: raw text, "What you said" vs "What was pasted" with changes highlighted, and each word's confidence |
| **Recap** | Newest feedback only: date, stage, summary, diagnosis progress, focus examples, also noticed, win, practice line, metrics, skill list, review status |
| **Settings** | Talk key, language (en-US default, en-IN), polish on/off, evening review on/off and time, excluded apps |

Each is a separate small window. There is no main window or sidebar.

## 6. Technical facts

- Swift and SwiftUI with AppKit where needed. About 3,000 lines in 19 Swift files. No third-party packages.
- Menu bar only, no Dock icon. App Sandbox is off. App deployment target: macOS 26.6. Runs on an Apple Silicon (M1) Mac with macOS 27.
- Frameworks: Speech, AVFoundation, FoundationModels, SQLite3, Accessibility, UserNotifications.
- `AppState.swift` coordinates everything. Others: `HotkeyMonitor`, `Transcriber`, `Polisher`, `Paster`, `Database`, `Exporter`, `Reviewer`, `ExcludedApps`, `Permissions`, and the view files.

**Storage** (in `~/SpeechCoach/`)
- `speechcoach.sqlite`, table `dictations`: `id, created_at, duration_ms, source_app_name, source_app_bundle_id, locale, raw_text, words_json, pasted_text`
- `speech-engine/`: the coaching engine. This folder is not under version control; the app's code is in git.

**Testing decisions:** en-US is the default because it made 2 errors in 53 words against 3 for en-IN, and kept every intended grammar mistake. Words under 0.75 confidence are highlighted in the app.

## 7. The coaching engine

The engine is a folder of written rules, not a trained model. Claude Code reads the rules and applies them.

**Evening review** (default 9 PM, or the next check after the Mac wakes):
1. Export today's dictations to `inbox/YYYY-MM-DD.json`. If there are none, skip the day.
2. Run `claude -p "review YYYY-MM-DD"`, allowed only to read and write files, with a 10-minute limit.
3. Claude updates `progress/patterns.json` and `progress/journey.json`, and writes `feedback/YYYY-MM-DD.json`.
4. The app loads the feedback into Recap and sends a notification.

Other engine commands: `diagnose`, `weekly review`, `recheck`, `where am I`. They have no UI.

### 39 patterns in 6 modules
- **Grammar (8):** `subject_verb`, `past_tense`, `missing_article`, `extra_article`, `plural`, `preposition`, `word_order`, `tense_consistency`
- **Vocabulary (7):** `overused_word`, `vague_phrase`, `redundancy`, `upgrade`, `collocation`, `phrasal_verb`, `idiom`
- **Indian English (10):** `do_the_needful`, `revert`, `prepone`, `itself_only`, `kindly_overuse`, `doubt_question`, `same_pronoun`, `out_of_station`, `pass_out`, `isnt_it_tag`
- **Range and coherence (4):** `low_sentence_variety`, `missing_linkers`, `jumbled_order`, `wordiness`
- **Fluency (5):** `long_pauses`, `repeat_words`, `self_corrections`, `restarts`, `filler_words`
- **Tone and clarity (5):** `unclear_ask`, `too_long_sentence`, `overly_formal`, `overly_blunt`, `apology_overuse`

### 17 skills shown to the user
Impact: 1 low to 3 high. Effort: 1 quick win to 3 slow.

| Skill | Patterns | Impact | Effort |
|---|---|---|---|
| Using a, an, the | missing_article, extra_article | 2 | 1 |
| Talking about the past | past_tense, tense_consistency | 3 | 2 |
| He/she/it + verb | subject_verb | 3 | 1 |
| One vs many | plural | 2 | 1 |
| Small linking words (in, on, about) | preposition | 2 | 2 |
| Asking questions naturally | word_order, isnt_it_tag | 2 | 2 |
| Saying it once | redundancy, repeat_words | 1 | 1 |
| Natural word pairs | collocation | 2 | 2 |
| Phrasal verbs and idioms | phrasal_verb, idiom | 1 | 3 |
| Precise words | overused_word, vague_phrase, upgrade | 2 | 2 |
| Writing for international clients | all Indian English patterns | 2 | 1 |
| Varied sentences | low_sentence_variety | 1 | 3 |
| Connecting ideas | missing_linkers, jumbled_order | 2 | 2 |
| Getting to the point | wordiness, too_long_sentence | 2 | 2 |
| Clear requests | unclear_ask | 3 | 1 |
| Right tone for the app | overly_formal, overly_blunt, apology_overuse | 1 | 2 |
| Speaking smoothly | long_pauses, restarts, filler_words | 1 | 3 |

`self_corrections` is only counted. It is healthy speech and belongs to no skill.

### The journey
The user should always know **where I am, what I'm working on and what's next**. Never show everything at once.

1. **Diagnosis:** until there are 5 days with dictation AND 1,500 words. Count silently and show one light observation a day.
2. **Path:** drop skills with fewer than 3 occurrences. Rank the rest by `rate × impact ÷ effort`, where rate is occurrences per 100 words. Start with an effort-1 skill from the top 3. Present a Communication profile: strengths, ranked problems and the first skill.
3. **Coaching:** exactly one active skill. Each day: up to 2 real examples (said → better → why), one win, one practice line, and at most one "also noticed".
4. **Mastered:** over the last 5 dictation days (at least 800 words), the rate is 50% of the starting rate or lower, and that holds on at least 4 of the 5 days.
5. **Paused:** under 20% improvement after 14 dictation days. Retry after two more skills.
6. **Refresh:** a mastered skill climbs above 75% of its starting rate for 3 dictation days. Run a 3-day refresh and keep the mastery.
7. **Re-check:** re-rank the remaining skills every 30 days.

**Skill states:** `mastered`, `active`, `refresh`, `paused`, `next`, `later`.
**Journey events:** `none`, `diagnosis_complete`, `skill_mastered`, `skill_paused`, `refresh_started`, `path_rechecked`.

### Coaching principles
- Judge only `raw_text`. Quote exact words. Never invent a mistake; if unsure, leave it out.
- Transcription errors are not the user's errors. Words under 0.5 confidence are not counted.
- Indian English is **regional, never "wrong"**. Offer an international alternative and let the user choose.
- Use real counts, not made-up scores. Use plain English, be kind and specific, and keep the user's voice.

### Feedback file
Required: `date`, `metrics`, `focus_items` (max 2), `all_issues`, `win`, `practice_line`, `journey`.
Optional: `engine_version`, `pattern_counts`, `improving_patterns`, `summary`, `also_noticed`.
Each issue has `module`, `pattern`, `dictation_id`, `said`, `better`, `why` and `severity` (`error`, `regional` or `style`).

## 8. Privacy

- Audio is never saved. Transcription and polish run on the Mac.
- **The evening review sends that day's dictation text to Anthropic** through the user's Claude Code account. It is on by default and can be turned off.
- In excluded apps, text is pasted but never saved. Defaults: 1Password, 1Password 7, Keychain Access and Passwords.
- Pause Saving keeps dictation working without saving it.
- Feedback must replace names, emails, phone numbers and company details with placeholders.

## 9. Known gaps

1. **The coaching loop is unproven.** One complete review still needs to succeed with real dictations.
2. **The privacy copy conflicts.** Setup says "Everything stays on this Mac", but the evening review sends text to Anthropic.
3. **Failures are easy to miss.** Microphone and paste failures appear only in the developer console. Review failures appear only in Recap.
4. **Missed days are not caught up.** The app can review only today.
5. **The Communication profile has no field** in the feedback format, so the app has nowhere to read it from.
6. **Some data is not shown:** journey events, improving patterns, words per minute, and starting vs current rates. Older recaps can't be opened.
7. **Confidence limits differ:** 0.75 in the app, 0.5 in the engine.

## 10. Design work ahead

**Proposed by the previous assistant, not yet approved by the user:**
- One main window with a sidebar, keeping the pill and menu bar separate.
- New screens: Home, Journey, Skill detail, Diagnosis with the Communication profile reveal, Practice, and milestone moments.
- New states: errors, privacy, empty states and a first-run tutorial.
- Order: Journey → Recap → Home → Live pill → History → Setup and Settings → Menu bar.

**The user's current goal:** start designing the UI for these modules.

## 11. Your first reply

Confirm in 3–5 lines what SpeechCoach is, what is built and what is not. Then ask which screen the user wants to design first. Don't write code until asked.
