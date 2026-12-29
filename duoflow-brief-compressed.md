# Duoflow dashboard build brief (compressed)

Source: https://claude.ai/artifact/4w4N67Fed6aCUy9W2262h1 (dated 16 Dec 2026). The original uses the old name, SpeechCoach.

## Working rules
- Audience: Ajmal, a product designer, not a Swift engineer. Use plain words; explain technical terms on first use.
- One build step at a time: plan → approval → build → must compile → say what changed, which files, how to test → wait for confirmation.
- Never change the dictation pipeline (`HotkeyMonitor`, `Transcriber`, `Polisher`, `Paster`, `Database` writes, `Exporter`, `Reviewer`). The dashboard only reads data.
- SwiftUI, AppKit and Swift Charts only; ask before anything else. If an Apple API behaves unexpectedly, stop and say so.
- One view per file, small subviews, no clever abstractions. Mock data until step 13; every screen must also look right with empty and first-week data.

## Goal and scope
Duoflow is a macOS 26+ menu bar app (Swift, SwiftUI, no sandbox). It dictates on-device, saves the raw transcript, pastes a polished version, and runs an evening review via Claude Code that writes `~/SpeechCoach/speech-engine/feedback/YYYY-MM-DD.json` and updates `progress/patterns.json` and `progress/journey.json`. The app was renamed from SpeechCoach; its data folder keeps the old name, so do not change that path.

Build one dashboard window showing how the user's English is growing. The mic pill stays 99% of use; the dashboard is about a minute each morning and evening.

- **In:** window with sidebar (Journey, Profile, Training, Words), Evolution trail + growth animal, moments, tokens + shared components, data layer (mock, then real), practice mic.
- **Out:** changes to dictation/polish/paste/saving/review; new engine logic (scores, upgrade bank, word of the day, levels: engine extended separately); pronunciation, accounts, sync, iPhone.
- **Existing windows:** Recap replaced by Journey (remove its menu item at step 13). History and Settings unchanged; History stays menu-bar only. Setup stays, shown before Welcome on first run.

## Principles and voice
1. Show results, never the machine: no mention of engine, Claude, reviews, exports, polish, models, sync, files or technical errors. Only exception: the privacy note in Setup and Welcome (see Decisions). Missing data → last good state or friendly empty state.
2. Train two aspects at a time: one Fix (basic slip), one Grow (stretch). Measure the rest quietly.
3. Vocabulary is the daily reward: the upgrade is the mission; word of the day is a bonus, never a task.
4. Examples quote the user's real sentences, with app and time.
5. Honest numbers: measured against the user's own first 5 days, never an exam grade.
6. The animal never goes down a level; missed days only make it rest.
7. Mac-native: sidebar, separate Settings (⌘,), keyboard access, light and dark.

Say "slips, habits, aspects", not "errors, mistakes, wrong, failed". "Your politeness improved 26%", not "Score: 63/100". "No talking today, see you tomorrow", not "No data available". Indian English is "Regional", never "Incorrect". Short, warm, specific; no exclamation marks on every line, no emoji in body text. No red anywhere: green = progress, cream = reward.

## Design tokens
Classroom brand: `#2F4F3E` board, `#FCE8A7` book page. All tokens in `DesignSystem/Theme.swift`, colours as named assets (Any/Dark). No raw hex in views.

| Token | Light | Dark | Use |
|---|---|---|---|
| board | #2F4F3E | #8FC4A6 | headings, progress, "now" shape, Fix tag, links |
| boardSurface | #2F4F3E | #1C2E25 | sidebar |
| reward | #FCE8A7 | #FCE8A7 | sidebar text + active item, Grow tag |
| rewardSurface | #FCE8A7 | #3A3422 | upgrade card (only full-colour card) |
| onReward | #2F4F3E | #FCE8A7 | text on rewardSurface |
| background | #F6F4EE | #121714 | window |
| card | #FFFFFF | #1B211D | cards |
| hairline | #D9D6CC | #2C342F | borders, dividers, chart rings |
| textPrimary | #1F2A24 | #EDEBE3 | main text |
| textSecondary | #4A4F49 | #B4B6AE | supporting text |
| textTertiary | #5E625C | #8F928A | labels, timestamps |
| started | #9A9C95 | #6F726B | dashed "when you started" shape |

4.5:1 text contrast in both modes. No gradients, no shadows.

**Type.** New York (`.system(design: .serif)`): display 30 semibold (word of the day, moment titles), greeting 28 semibold, phrase 22 semibold (upgrade), quote 15 regular. SF Pro: title 17 semibold, headline 14 semibold, body 14, callout 13, caption 12, sectionLabel 11 semibold uppercase 0.08em. SF Pro Rounded: score 24 bold monospaced digits.

**Layout.** Spacing 4/8/12/16/20/24/32; card padding 20, card gap 20, screen padding 28 × 32. Radius: cards 12, inner 10, chips/buttons capsule. 1 pt hairline borders. Hit area ≥ 44 × 44.

**Motion.** `.spring(duration: 0.35)`; celebrations ≤ 1.2 s; Reduce Motion → cross-fades only.

## App structure
- Single `Window("Duoflow", id: "dashboard")`, not `WindowGroup`. Default 1200 × 820, min 960 × 640. `NavigationSplitView` + a `NavigationStack` per section.
- `.regular` activation while open (Dock icon), `.accessory` on close; reuse `WindowFront.swift`.
- Moments = full-window `ZStack` overlay on `boardSurface`, not a separate window.
- Opens from: first menu bar item "Open Duoflow" (⌘O while the menu is open); notifications (right screen and state); first run: Setup → Welcome → Journey in first-5-days state.
- Sidebar (220 pt, boardSurface, reward text): app name; Journey `map`, Profile `person.text.rectangle`, Training `target`, Words `book.closed`; selected = reward capsule, board text. Bottom: animal badge ("Level 8 · Wolf", streak) → Evolution trail; Settings button.

| View | Purpose | Reached from |
|---|---|---|
| JourneyView | home: path, position, training, today | sidebar (default) |
| ProfileView | 8 areas | sidebar, spider chart link |
| AreaDetailView | one area's aspects, examples, status | Profile, spider axis |
| TrainingView | now, coming up, achieved | sidebar, training cards |
| AspectDetailView | rule, examples, practice, trend | Training, training card |
| WordsView | upgrades and new words | sidebar |
| WordDetailView | contexts, practice, uses | Words, upgrade card |
| EvolutionTrailView | 18 animals, 6 worlds | animal badge (sidebar, Journey header) |

Files: `DesignSystem/Theme.swift`; `Dashboard/` with `DashboardWindow.swift` (split view + moment overlay), `DashboardSection.swift` (enum), `Sidebar/SidebarView.swift`, `Journey/ Profile/ Training/ Words/ Evolution/ Moments/ Components/`, and `Data/` (`DashboardModels`, `DashboardStore`, `MockDashboardSource`, `EngineDashboardSource`).

## Shared components (step 1, each with light + dark `#Preview`)
- **Card:** card fill, hairline, radius 12, padding 20; `.reward` variant = rewardSurface + onReward.
- **SectionLabel:** sectionLabel style, textTertiary.
- **FocusTag:** capsule; FIX = board fill, reward text; GROW = reward fill, board text.
- **ScoreDelta:** "52 → 68", start textTertiary, now board; never a % sign.
- **Sparkline:** `LineMark`, 110 × 30, 2 pt board, no axes, last 14 days.
- **ProgressBar:** 6 pt capsule, hairline track, board fill, caption below ("2 more good days to achieve").
- **StateChip** (upgrade mission states): done = board outline + ✓; complete = board fill, reward text; pending = dashed textTertiary.
- **QuoteBlock** (every real example): said (quote, textSecondary) → better (headline, board) → why (callout) + meta caption "Fix · Slack · 3:12 pm".
- **JourneyStrip:** chips joined by dashes; done outline + ✓, now board fill, next dashed; scrolls sideways on overflow.
- **AnimalBadge:** circle, 32 sidebar / 64 header / 160 trail and moments; awake or resting.
- **EmptyState:** short serif sentence + one callout line; no illustration.
- **SpiderChart:** `Path` in `GeometryReader`. Clockwise from top: Grammar, Vocabulary, Articulation, Clarity, Structure, Politeness and tone, Fluency, Global English. Scale 0–100; rings at 25/50/75/100 and spokes in hairline. Started polygon: `started`, 1.5 pt, dash (3,3), no fill. Now polygon: board, 2 pt, 12% fill. Training areas: semibold board label + " · fix"/" · grow", 5 pt dot. Labels 16 pt outside, aligned by angle. Hover tooltip "Grammar · 52 → 68"; click → Area detail. Now shape grows from started in 0.8 s. Legend below: dashed line "When you started", filled square "Now". VoiceOver: one element "Your English", value lists areas ("Grammar 68, up from 52").
- **PracticeMic:** 44 pt capsule, `mic`. idle → listening (live text + level meter) → checking → ✓ "Nice" / "Try once more". Uses the on-device transcriber through a separate entry point: nothing saved, pasted or reviewed. Show the plan before coding. Pass = transcript contains the phrase's key words, ignoring case and punctuation. Each pass fills one of 3 dots on the upgrade card.

## Journey (home)
Answers: where am I, what am I training, what is today's step. The design-canvas wireframe is the layout reference. `ScrollView`, max width 1040 centred; two-column rows use an adaptive grid (320 min).

1. **Header:** time-based greeting ("Good evening, Ajmal.") + headline on the biggest change ("Your politeness and tone improved 26% in 3 weeks."). Right: animal 64, "Day 18 of your journey", bar "5 days to Deer"; animal → trail.
2. **Strip:** ✓ Getting to know you — ✓ Your profile — ✓ Pair 1 · past tense + clarity — Now · pair 2 — Next · structure.
3. **Where you are | Training now:** spider chart, legend, "Open your profile →" | "TRAINING NOW · WEEK 2 OF 2", Fix then Grow inner cards: tag + "Grammar · a / an / the", ScoreDelta, Sparkline, evidence ("Today: 'a new laptop' ✓ · 2 slips, was 7"), ProgressBar; click → Aspect detail.
4. **Heading:** "Today on your journey".
5. **Upgrade (`.reward`) | Word of the day**
   - Upgrade: "YOUR UPGRADE TODAY", "You often say (6× in Slack)" + user's phrase, "Try" + better phrase. Morning: 3 empty dots, PracticeMic "Say it 3 ways", "See examples" disclosure (3 sentences). After: chips "✓ Practised", "✓ Used 2× today", "Complete" once used in real work, with the real sentence. Phrase → Word detail.
   - Word: "WORD OF THE DAY · FOR DESIGNERS" (user's profession), word, one-line meaning, example. Chip "Not used yet · bonus if you do" or "Used it in Slack".
6. **Moments from today:** up to 2 QuoteBlocks from the training aspects, split by a hairline.
7. **Footer:** "1,240 words today · 6-day streak · Tomorrow's upgrade arrives at 9 AM".

**States** (the store picks; the view only renders):

| State | When | Changes |
|---|---|---|
| Getting to know you | < 5 active days or < 1,500 words | No spider, training or upgrade. One large card: ring "Day 3 of 5", "820 of 1,500 words", one light observation. Word of the day still shows. First chip is Now. |
| Morning | before today's review | Row 5 moves under the strip, upgrade in morning form; Moments from today hidden |
| Evening | review ready | Layout above; upgrade shows its result |
| Quiet day | evening, no dictation | EmptyState "No talking today, see you tomorrow."; upgrade says "This one carries over to tomorrow." |
| Week's end | weekly check-in ready | Slim board banner above header, "Your week is ready" + "Open" → Weekly check-in |

## Other screens
Each starts with a title and one callout sentence saying what it is for.

- **Profile:** plain-words level ("Confident speaker, growing into polished"), "Measured since 1 Dec"; spider ≤ 440 pt; 2–3 strengths first with a short line; all areas, training first (name, score, "+16", Sparkline, chevron → Area detail); Pronunciation muted, "Coming later", not clickable.
- **Area detail:** aspects as start → now bars, chip (Strong/Training/Coming up/Achieved), 2 QuoteBlocks.
  - Grammar: tense, a/an/the, he/she + verb, plurals, small linking words
  - Vocabulary: range, precise words, natural word pairs, phrasal verbs
  - Articulation: sharper phrasing, saying more with less
  - Clarity: clear requests, getting to the point
  - Structure: connecting ideas, varied sentences
  - Politeness and tone: softening requests, right tone for the person, not too blunt or stiff
  - Fluency: pace, pauses, repeats
  - Global English: phrases international clients understand
- **Training:** larger Fix/Grow cards with days left + mastery bar; Coming up: next 3–4 aspects, one reason each ("You do this most", "Clients notice this") and "Swap into next pair"; Achieved: date, before → after ("a / an / the · 7 slips a day → 1 · 12 Jan"), "Refresh" chip if slipped.
- **Aspect detail:** one-line description, simple rule, 3–4 QuoteBlocks, practice lines with PracticeMic, score line chart with the start as a dashed rule.
- **Words:** segmented Upgrades | New words; one list with three sections, not nested tabs. Owned count at top: "24 words and phrases are yours".
  - Up next: plain phrases ranked by frequency with usage bar ("basically · 50"); none for New words
  - Learning: upgrades with next recall date / words seen, not yet used
  - Owned: old → new counts ("basically 50 → 12") / words the app heard you use
- **Word detail:** your sentences with the old phrase, better version per context, meaning, PracticeMic, uses since.
- **Evolution trail:** one sideways-scrolling path; each world a tinted, named band. Passed: solid, with date and achievement ("Fox · first aspect achieved"). Current: 160, reward ring, gently animated, "You are here". Next: dashed outline + what it takes ("5 more active days"). Further: silhouettes with "?", names hidden until the previous level. Opens at the current animal.

## Moments
Rare, chalkboard-like: boardSurface, reward text, one display title, short body, one primary button. One `MomentView` taking a `Moment`, plus a small view per kind.

| Moment | When | Middle | Button |
|---|---|---|---|
| Welcome | first run, after Setup | Two lines on the app; "What do you do?" text field (suggestions: Designer, Engineer, Product manager, Marketer, Consultant), sets word-of-the-day profession | Start talking |
| Profile reveal | diagnosis complete | Spider draws in; strengths; ranked slips with user's sentences; "We'll fix a / an / the and grow politeness first, because…" | Start training (quieter: Swap one) |
| Upgrade complete | evening, used in real work | Real sentence; "24 words and phrases are yours" | See tomorrow's at 9 AM |
| Aspect achieved | aspect meets target | Before → after numbers; two sentences then vs now; spider grows | Pick the next aspect |
| Level up | new level | Animal transforms (1.2 s); "Your fox became a wolf. You're moving faster." | Keep going |
| New chapter | every third level | Bigger; background becomes new world; "Welcome to the plains. Your English is galloping now." | Explore the trail |
| Weekly check-in | weekly | What improved, best upgrade, words owned, spider vs last week, "Your wolf ran 6 of 7 days"; continue or change the pair | Start next week |
| Refresh | achieved aspect slips | "a / an / the is slipping a bit. 3 days of refresh." | Start refresh |

One at a time, priority: Profile reveal, Aspect achieved, New chapter, Level up, Upgrade complete, Weekly check-in, Refresh. Each shows once, then is marked seen. Esc or close dismisses; never blocks the app.

## Growth animals
Active days = days with ≥ 1 dictation, total, not consecutive. Format: level animal (active days).

- The ground (crawling): 1 Ant (0), 2 Beetle (2), 3 Frog (4)
- The meadow (scurrying): 4 Mouse (6), 5 Squirrel (8), 6 Rabbit (11)
- The forest (trotting): 7 Fox (14), 8 Wolf (18), 9 Deer (23)
- The plains (galloping): 10 Zebra (29), 11 Horse (36), 12 Cheetah (44)
- Age of giants (roaring), + 2 aspects achieved: 13 Raptor (54), 14 Triceratops (65), 15 T-rex (77)
- The sky (soaring), + 4 aspects achieved: 16 Pterodactyl (90), 17 Quetzalcoatlus (110), 18 Dragon (130)

Rules: store the highest level, never show lower. Awake if dictated today or yesterday; resting (eyes closed, still) after 2+ missed days; wakes on next dictation. Bar: "5 days to Deer", or if gated "Achieve 2 aspects to become a Raptor". Levels 4/7/10/13/16 trigger New chapter instead of Level up. Keep the table as one array in `GrowthLevels.swift`.

Art: original chalk-line drawings, cream on board green. Assets `animal-01-ant` … `animal-18-dragon` in an `Animals` folder, plus `world-1` … `world-6`. Until then: placeholder circle with level number, name and `pawprint`; use the image if it exists, so no code change later. Locked = solid silhouette with "?".

## Data
Views read one `DashboardSnapshot` from an `@Observable DashboardStore`; never files or the database.

```swift
protocol DashboardSource { func load() async -> DashboardSnapshot }

enum JourneyState: String, Codable { case gettingToKnowYou, morning, evening, quietDay }
enum Area: String, Codable, CaseIterable { case grammar, vocabulary, articulation, clarity, structure, politeness, fluency, globalEnglish }
enum FocusKind: String, Codable { case fix, grow }

struct DashboardSnapshot: Codable {
    var userName: String
    var profession: String
    var journeyDay: Int            // days since the first dictation
    var activeDays: Int            // days with at least one dictation
    var streakDays: Int
    var lastActiveDate: Date?
    var state: JourneyState
    var weekReady: Bool
    var headline: String?
    var diagnosis: DiagnosisProgress?
    var stages: [JourneyStage]
    var areas: [AreaScore]         // 8, in Area order; empty before the reveal
    var training: TrainingPair?
    var comingUp: [PlannedAspect]
    var achieved: [AchievedAspect]
    var upgrade: Upgrade?
    var wordOfDay: WordOfDay?
    var momentsToday: [Example]
    var vocabulary: [VocabItem]
    var wordsToday: Int
    var pendingMoments: [Moment]
}

struct DiagnosisProgress: Codable { var day, daysNeeded, words, wordsNeeded: Int; var observation: String? }
struct JourneyStage: Codable, Identifiable { var id: String; var title: String; var status: Status
    enum Status: String, Codable { case done, now, next } }
struct AreaScore: Codable { var area: Area; var start, now: Int; var history: [Int]; var aspects: [AspectScore] }
struct AspectScore: Codable, Identifiable { var id, name: String; var start, now: Int
    var status: Status; var examples: [Example]
    enum Status: String, Codable { case strong, training, comingUp, achieved } }
struct TrainingPair: Codable { var fix, grow: TrainingAspect; var week, weeksTotal: Int }
struct TrainingAspect: Codable { var area: Area; var aspectID, name: String; var start, now: Int; var history: [Int]
    var todayEvidence: String; var mastery: Double; var masteryCaption: String }
struct PlannedAspect: Codable, Identifiable { var id, name, reason: String; var kind: FocusKind }
struct AchievedAspect: Codable, Identifiable { var id, name, beforeAfter: String; var date: Date; var needsRefresh: Bool }
struct Example: Codable, Identifiable { var id, said, better, why, app: String; var kind: FocusKind; var time: Date }
struct Upgrade: Codable { var id, yourPhrase, mainApp, betterPhrase: String; var timesSaid: Int
    var suggestions: [String]; var practised: Int; var usedToday: Int; var usedSentence: String? }
struct WordOfDay: Codable { var word, meaning, example: String; var usedIn: String? }
struct VocabItem: Codable, Identifiable { var id, text: String; var better: String?; var kind: Kind; var status: Status
    var count: Int; var oldCount, newCount: Int?; var nextRecall: Date?
    enum Kind: String, Codable { case upgrade, newWord }
    enum Status: String, Codable { case upNext, learning, owned } }
struct Moment: Codable, Identifiable { var id: String; var kind: Kind
    enum Kind: String, Codable { case welcome, profileReveal, upgradeComplete, aspectAchieved, levelUp, newChapter, weeklyCheckIn, refresh } }
```

Growth level is not in the snapshot: the store computes it from `activeDays`, achieved count and highest level (`UserDefaults`).

**Mocks** (switchable from a DEBUG-only menu in the window):
- `.evening`: the wireframe. Day 18, Wolf, Fix "a / an / the" 52 → 68, Grow "softening requests" 50 → 63, upgrade "getting out of office to buy something" → "stepping out for an errand" (used 2×), word "friction", 2 examples, 1,240 words, 6-day streak
- `.morning`: same, upgrade not started, no examples
- `.gettingToKnowYou`: day 3 of 5, 820 of 1,500 words, one observation, word of the day only
- `.quietDay`: evening, no dictation
- `.empty`: brand-new user

Spider scores: Grammar 52→68, Vocabulary 64→70, Articulation 48→56, Clarity 60→66, Structure 55→60, Politeness and tone 50→63, Fluency 70→72, Global English 58→64.

**Real sources (step 13):**
- Available: journeyDay, activeDays, streakDays, wordsToday (SQLite `dictations`); state (time of day, today's dictations, whether today's feedback file exists); diagnosis and early stages (`progress/journey.json`, feedback file → `journey`); momentsToday (latest feedback → `focus_items`: `said`, `better`, `why`, `dictation_id`)
- Build in the app: wordOfDay (bundled `WordsOfTheDay.json`, per profession, by date)
- Not yet, hide blocks until the engine provides them: areas, training, comingUp, achieved, headline, upgrade, vocabulary

Missing field → hide the block or show Getting to know you. Log errors to the console, never on the dashboard.

## Build steps (and tests)
1. **Tokens + components.** Previews look right in light and dark.
2. **Data layer + five mocks.** Builds; a preview renders the `.evening` greeting.
3. **Window + sidebar**, placeholder screens, menu item, Dock icon, mock switcher. One window at front; sections switch; closing removes Dock icon; dictation still works.
4. **Journey, evening**, grey box for the spider. Matches wireframe; narrow window stacks rows.
5. **Spider chart.** Two shapes, highlighted axes, tooltip, axis click opens that area's Area detail (a placeholder page until step 7), dark mode, VoiceOver.
6. **Journey states** + week's-end banner + `.empty`. Each mock matches the states table.
7. **Profile + Area detail.** Strengths first; bars and examples; Pronunciation "Coming later".
8. **Training + Aspect detail.** Swap buttons, Achieved list, score chart.
9. **Words + Word detail.** Segments, three sections, owned count.
10. **Growth animals**, badges, trail. 18 days = Level 8 Wolf, "5 days to Deer"; 60 days + 1 aspect stays Cheetah with gate message; trail opens at current animal.
11. **Moments**, queue, seen flags. Trigger each from Debug; shows once; Esc closes; New chapter replaces Level up at 4/7/10/13/16.
12. **Practice mic** (plan first). Fills a dot; nothing in History, nothing pasted; dictation unchanged.
13. **Real data**; "Open Duoflow" replaces Recap. Real counts and examples; still opens without errors if the engine folder is renamed.
14. **Notifications:** "Today's upgrade" 9 AM (only after reveal), "Your day is ready" after review, "Your profile is ready", "Your week is ready". Fire each from Debug; opens the right place.
15. **Polish:** arrow keys in sidebar, ⌘1–4, VoiceOver, contrast, Reduce Motion, 960 × 640. Use with keyboard only, then VoiceOver.

## Done when
- [ ] One dashboard window opens at the front; Dock icon only while open
- [ ] Journey shows all five states from mocks, and real data after step 13
- [ ] Profile, Training and Words open details, each with a way back
- [ ] Spider shows both shapes, highlights training areas, opens an area on click
- [ ] Animal follows the 18-level table, never shrinks, rests after 2 missed days
- [ ] Each moment shows once, in priority order, closes with Esc
- [ ] Practice mic fills dots, never saves or pastes
- [ ] No mention of engine, Claude, reviews, files or technical errors, except the privacy note in Setup and Welcome
- [ ] 4.5:1 contrast in both modes; no red
- [ ] Works with keyboard only, VoiceOver, Reduce Motion, and at 960 × 640
- [ ] Dictation, polish, paste, History and evening review unchanged

## Decisions already made (not covered above)
- Section names have no "My".
- A pair runs until achieved, at most 2 weeks. Swaps affect the next pair, never the current one.
- Word of the day starts with 60 words for designers.
- Kudos in the evening only; the mic pill never shows coaching.
- Privacy: Setup's "Everything stays on this Mac" must change to say dictation and polish stay on the Mac, and the evening review sends that day's text to Anthropic through Claude Code (can be turned off in Settings). Say the same in Welcome. This note is the one exception to principle 1; the existing Settings window is unchanged.
