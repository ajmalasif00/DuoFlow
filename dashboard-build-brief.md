# SpeechCoach dashboard build brief

Dec 16, 2026 · @Ajmal

## How to use this brief

This brief tells Claude Code how to build the SpeechCoach dashboard in SwiftUI, inside the existing Xcode project. Save it as `dashboard-build-brief.md` next to `SpeechCoach.xcodeproj` (Export → Markdown), then start Claude Code in that folder in plan mode and say: *"Read dashboard-build-brief.md and plan step 1."*

**Who you are working with:** Ajmal, a product designer, not a Swift engineer. Explain in plain words; explain any technical term the first time.

**How to work**

1. Work one build step at a time (see Build steps). Plan first, wait for approval, then build.
2. After each step: it must compile, then say what changed, which files, and exactly how to test it.
3. Never change the dictation pipeline (`HotkeyMonitor`, `Transcriber`, `Polisher`, `Paster`, `Database` writes, `Exporter`, `Reviewer`). The dashboard only reads data.
4. No third-party packages. Swift Charts, SwiftUI and AppKit only. Ask before anything else.
5. If an Apple API behaves differently than this brief expects, stop and say so. Don't work around it silently.
6. Keep code simple and readable: one view per file, small subviews, no clever abstractions.
7. Use mock data until step 13. Every screen must also look right with empty and first-week data.

## Goal and scope

Build one dashboard window that shows the user how their English is growing. The mic pill stays the main tool (99% of use); the dashboard is a short visit, about a minute in the morning and a minute in the evening.

**Context:** SpeechCoach is a macOS menu bar app (Swift, SwiftUI, macOS 26+, no sandbox). It dictates on-device, saves the raw transcript, pastes a polished version, and runs an evening review with Claude Code that writes `~/SpeechCoach/speech-engine/feedback/YYYY-MM-DD.json` and updates `progress/patterns.json` and `progress/journey.json`.

**In scope**

- A main dashboard window with a sidebar: Journey (home), Profile, Training, Words.
- An Evolution trail screen and the growth animal in the header.
- Moments: full-window celebrations (Welcome, Profile reveal, Level up, New chapter, Upgrade complete, Aspect achieved, Weekly check-in, Refresh).
- A design token file and a small set of shared components.
- A data layer with a mock source first, then a source that reads the engine's files.
- The practice mic on the upgrade card.

**Not in scope**

- Any change to dictation, polish, paste, saving or the review job.
- New engine logic (scores, upgrade bank, word of the day, levels). Build the UI against the data models in this brief; the engine will be extended separately to fill them.
- Pronunciation, accounts, sync, iPhone.

**Existing windows**

- **Recap** is replaced by Journey. Remove its menu item once Journey works (step 13).
- **History** and **Settings** stay as they are. History is not part of the dashboard; keep it in the menu bar menu only.
- **Setup** (permissions) stays, and is shown before the Welcome moment on first run.

## Experience principles and voice

Every screen follows these rules. When in doubt, choose the option that shows the user's growth and hides the machine.

1. **Show results, never the machine.** No screen mentions the engine, Claude, reviews, exports, polish, models, sync, files or errors in technical words. If data is missing, show the last good state or a friendly empty state.
2. **Train two aspects at a time.** One Fix (a basic slip) and one Grow (a stretch just above the user's level). Everything else is measured quietly.
3. **Vocabulary is the daily reward.** The upgrade (a sharper phrase from the user's own speech) is the daily mission. The word of the day is a bonus, never a task.
4. **The user's words are the lesson.** Examples always quote real sentences, with the app and time.
5. **Honest numbers.** Scores are measured against the user's own first 5 days. Never present a score as an exam grade.
6. **Grow, never shrink.** The growth animal never goes down a level. Missing days only makes it rest.
7. **Mac-native.** Sidebar navigation, a separate Settings window (⌘,), keyboard access, light and dark mode.

**Voice**

| Use | Avoid |
| --- | --- |
| slips, habits, aspects | errors, mistakes, wrong, failed |
| "Your politeness improved 26%" | "Score: 63/100" |
| "No talking today, see you tomorrow" | "No data available" |
| "Regional" for Indian English phrases | "Incorrect" for Indian English phrases |
| Short, warm, specific sentences | Exclamation marks on every line, emoji in body text |

No red anywhere. Green (the board colour) means progress; cream means reward.

## Brand and design tokens

The brand is a classroom: **#2F4F3E** is the board (structure, progress, authority) and **#FCE8A7** is the warm page of a book (reward, warmth). Every token lives in `tokens/` (see `systemize/README.md`). Run `node scripts/build-tokens.mjs` after editing; it writes `DesignSystem/Theme.generated.swift` and the colours in `DesignSystem/Tokens.xcassets` (Any and Dark appearances). Never edit the generated files by hand. Views never use raw hex values.

**Colours**

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| `board` | #2F4F3E | #8FC4A6 | Headings, progress fills, "now" shape, Fix tag, links |
| `boardSurface` | #2F4F3E | #1C2E25 | Sidebar background |
| `reward` | #FCE8A7 | #FCE8A7 | Text and active item on the sidebar, Grow tag fill |
| `rewardSurface` | #FCE8A7 | #3A3422 | The upgrade card (the only full-colour card) |
| `onReward` | #2F4F3E | #FCE8A7 | Text on `rewardSurface` |
| `background` | #F6F4EE | #121714 | Window background |
| `card` | #FFFFFF | #1B211D | Cards |
| `hairline` | #D9D6CC | #2C342F | Borders, dividers, chart rings |
| `textPrimary` | #1F2A24 | #EDEBE3 | Main text |
| `textSecondary` | #4A4F49 | #B4B6AE | Supporting text |
| `textTertiary` | #5E625C | #8F928A | Labels, timestamps |
| `started` | #9A9C95 | #6F726B | The dashed "when you started" shape |

Text must meet 4.5:1 contrast on its background in both modes. No red, no gradients, no shadows.

**Type**

SF Pro for the interface. New York (`.system(design: .serif)`) for the "book" moments: the greeting, the upgrade phrase, the word of the day, quotes of the user's speech.

| Style | Font | Size / weight | Used for |
| --- | --- | --- | --- |
| `display` | New York | 30 semibold | Word of the day, moment titles |
| `greeting` | New York | 28 semibold | "Good evening, Ajmal." |
| `phrase` | New York | 22 semibold | The upgrade phrase |
| `quote` | New York | 15 regular | The user's sentences |
| `title` | SF Pro | 17 semibold | Screen titles |
| `headline` | SF Pro | 14 semibold | Card titles, aspect names |
| `body` | SF Pro | 14 regular | Body text |
| `callout` | SF Pro | 13 regular | Supporting lines |
| `caption` | SF Pro | 12 regular | Meta: app, time |
| `sectionLabel` | SF Pro | 11 semibold, uppercase, 0.08em tracking | Card labels like "WHERE YOU ARE" |
| `score` | SF Pro Rounded | 24 bold, monospaced digits | "52 → 68" |

**Spacing, shape, motion**

- Spacing scale: 4, 8, 12, 16, 20, 24, 32. Card padding 20; gap between cards 20; screen padding 28 × 32.
- Corners: cards 12, inner cards 10, chips and buttons capsule. Borders 1 pt `hairline`.
- Minimum hit area 44 × 44 pt for anything clickable.
- Motion: `.spring(duration: 0.35)` for state changes; celebrations up to 1.2 s. With Reduce Motion on, use cross-fades only.

## App structure

One window, a sidebar of four sections, drill-down pages inside each, and moments shown as a full-window layer on top.

**The window**

- A single `Window("SpeechCoach", id: "dashboard")` scene (not a `WindowGroup`, so it never opens twice). Default size 1200 × 820, minimum 960 × 640.
- Root: `NavigationSplitView`. Sidebar on the left; each section's detail uses a `NavigationStack` for drill-down pages.
- While the window is open, switch the app to `.regular` activation so it gets a Dock icon and comes to the front; switch back to `.accessory` when it closes. Reuse the existing window-front helper (`WindowFront.swift`).
- Moments are a full-window overlay (`ZStack` above the split view, `boardSurface` background), not a separate window.

**How it opens**

- Menu bar menu: a new first item, "Open SpeechCoach" (⌘O while the menu is open).
- Notifications: tapping one opens the window on the right screen and state (see Build steps, step 14).
- First run: Setup (permissions, existing) → Welcome moment → Journey in its first-5-days state.

**Sidebar** (`boardSurface` background, `reward` text, 220 pt wide)

1. App name "SpeechCoach" at the top.
2. Four items, each an SF Symbol and a label: **Journey** (`map`), **Profile** (`person.text.rectangle`), **Training** (`target`), **Words** (`book.closed`). Selected item: `reward` capsule background, `board` text.
3. At the bottom: the growth animal badge (small animal, "Level 8 · Wolf", streak line) which opens the Evolution trail, and a Settings button that opens the existing Settings window.

**Screens**

| Screen | SwiftUI view | Purpose | Reached from |
| --- | --- | --- | --- |
| Journey | `JourneyView` | Home: the whole path, where you are, training, today | Sidebar (default) |
| Profile | `ProfileView` | Your English across 8 areas | Sidebar; spider chart link |
| Area detail | `AreaDetailView` | One area's aspects, examples, status | Profile; a spider chart axis |
| Training | `TrainingView` | Training now, coming up, achieved | Sidebar; training cards |
| Aspect detail | `AspectDetailView` | Rule, examples, practice, trend | Training; a training card |
| Words | `WordsView` | Upgrades and new words | Sidebar |
| Word detail | `WordDetailView` | One upgrade or word: contexts, practice, uses | Words; the upgrade card |
| Evolution trail | `EvolutionTrailView` | The 18 animals and 6 worlds | Animal badge (sidebar, Journey header) |

**Files** (new group `Dashboard/` in the app target)

```
DesignSystem/Theme.generated.swift    generated from tokens/ (plus Theme+Motion, Theme+Styles by hand)
Dashboard/DashboardWindow.swift        root split view + moment overlay
Dashboard/DashboardSection.swift       enum: journey, profile, training, words
Dashboard/Sidebar/SidebarView.swift
Dashboard/Journey/…                    JourneyView + its cards
Dashboard/Profile/…  Training/…  Words/…  Evolution/…  Moments/…
Dashboard/Components/…                 shared components
Dashboard/Data/DashboardModels.swift   Codable structs
Dashboard/Data/DashboardStore.swift    @Observable, holds the snapshot
Dashboard/Data/MockDashboardSource.swift
Dashboard/Data/EngineDashboardSource.swift   reads engine files (step 13)
```

## Shared components

Build these first (step 1), each with a SwiftUI `#Preview` in light and dark mode. Screens are assembled from them.

| Component | What it looks like | Notes |
| --- | --- | --- |
| `Card` | `card` fill, 1 pt `hairline` border, radius 12, padding 20 | Variant `.reward`: `rewardSurface` fill, text `onReward` |
| `SectionLabel` | `sectionLabel` style, `textTertiary` | e.g. "WHERE YOU ARE" |
| `FocusTag` | Small capsule: Fix = `board` fill + `reward` text; Grow = `reward` fill + `board` text | Text "FIX" / "GROW" |
| `ScoreDelta` | "52 → 68" in `score` style; start number `textTertiary`, now number `board` | Never shows a percentage sign on scores |
| `Sparkline` | Swift Charts `LineMark`, 110 × 30, 2 pt `board` line, no axes | Last 14 days |
| `ProgressBar` | 6 pt capsule, `hairline` track, `board` fill, caption below ("2 more good days to achieve") |  |
| `StateChip` | Capsule: done = `board` outline + ✓; complete = `board` fill + `reward` text; pending = dashed `textTertiary` | Upgrade mission states |
| `QuoteBlock` | Said (`quote`, `textSecondary`) → better (`headline`, `board`) → why (`callout`) + meta (`caption`: "Fix · Slack · 3:12 pm") | Used for every real example |
| `JourneyStrip` | Stage chips joined by short dashes: done = outline + ✓, now = `board` fill, next = dashed | Scrolls sideways if it overflows |
| `SpiderChart` | See below |  |
| `PracticeMic` | 44 pt capsule button with `mic` symbol | See below |
| `AnimalBadge` | The growth animal in a circle; sizes 32 (sidebar), 64 (header), 160 (trail, moments) | Energy state: awake or resting |
| `EmptyState` | Short serif sentence + one `callout` line, no illustration needed | "No talking today, see you tomorrow." |

**SpiderChart**

- Eight axes in this fixed order, starting at the top and going clockwise: Grammar, Vocabulary, Articulation, Clarity, Structure, Politeness and tone, Fluency, Global English.
- Scale 0–100. Rings at 25, 50, 75 and 100 and the 8 spokes in `hairline`.
- "When you started" polygon: `started` colour, 1.5 pt, dashed (3, 3), no fill. "Now" polygon: `board`, 2 pt stroke, `board` fill at 12%.
- The two training areas: label in `board` semibold with " · fix" or " · grow", and a 5 pt dot on the "now" polygon.
- Labels sit 16 pt outside the 100 ring, aligned by angle so they never overlap the chart.
- Hover an axis: tooltip "Grammar · 52 → 68". Click an axis: open that Area detail.
- On appear, the "now" shape grows from the "started" shape in 0.8 s (cross-fade with Reduce Motion).
- A legend under it: dashed line "When you started", filled square "Now".
- Build it with SwiftUI `Path` shapes in a `GeometryReader` (Swift Charts has no radar chart).
- VoiceOver: one element, label "Your English", value listing each area, e.g. "Grammar 68, up from 52".

**PracticeMic**

- States: idle → listening (live text + small level meter) → checking → ✓ "Nice" or "Try once more".
- Uses the existing on-device transcriber in a separate practice mode: nothing is saved to the dictations table, nothing is pasted, nothing goes to the review. Add a separate entry point for this; normal dictation must behave exactly as before. Show this plan before coding it.
- Pass rule (simple, on-device): the transcript contains the target phrase's key words, ignoring case and punctuation. The evening review can judge quality later.
- Each passed sentence fills one of three dots on the upgrade card.

## Journey screen (home)

Journey answers three questions, top to bottom: where am I on the whole journey, what am I training, and what is today's step. The wireframe on the design canvas is the reference for this screen's layout.

**Layout** (a `ScrollView`, content max width 1040 pt, centred; two-column rows use an adaptive grid with a 320 pt minimum, so they stack in a narrow window)

| Order | Block | Content |
| --- | --- | --- |
| 1 | Header | Left: greeting in `greeting` style ("Good morning/afternoon/evening, Ajmal." by time of day) and one headline sentence about the biggest change ("Your politeness and tone improved 26% in 3 weeks."). Right: `AnimalBadge` (64), "Day 18 of your journey", and a thin bar "5 days to Deer". Clicking the animal opens the Evolution trail. |
| 2 | Journey strip | `JourneyStrip`: ✓ Getting to know you — ✓ Your profile — ✓ Pair 1 · past tense + clarity — Now · pair 2 — Next · structure |
| 3 | Where you are \| Training now | Left `Card`: "WHERE YOU ARE", `SpiderChart`, legend, link "Open your profile →". Right `Card`: "TRAINING NOW · WEEK 2 OF 2" with two inner cards, Fix then Grow. Each: `FocusTag` + "Grammar · a / an / the", `ScoreDelta`, `Sparkline`, today's evidence ("Today: 'a new laptop' ✓ · 2 slips, was 7"), `ProgressBar` + caption. Clicking an inner card opens its Aspect detail. |
| 4 | Heading | "Today on your journey" in `title` style |
| 5 | Your upgrade \| Word of the day | Left: the upgrade `Card(.reward)`. Right: word of the day `Card`. Details below. |
| 6 | Moments from today | `Card` with up to 2 `QuoteBlock`s from the training aspects, divided by a hairline |
| 7 | Footer | `caption`: "1,240 words today · 6-day streak · Tomorrow's upgrade arrives at 9 AM" |

**Upgrade card**

- "YOUR UPGRADE TODAY", then "You often say (6× in Slack)" and the user's phrase in `quote` style, then "Try" and the better phrase in `phrase` style.
- Morning: three empty dots + `PracticeMic` ("Say it 3 ways") and a disclosure "See examples" with 3 suggested sentences.
- After practice: `StateChip`s "✓ Practised", "✓ Used 2× today", and "Complete" (filled) once used in real work; show the real sentence where it was used.
- Clicking the phrase opens its Word detail.

**Word of the day card**

- "WORD OF THE DAY · FOR DESIGNERS" (the user's profession), the word in `display` style, a one-line meaning, one example in `quote` style.
- A pending `StateChip` "Not used yet · bonus if you do", or a done chip "Used it in Slack" when the app heard it.

**The five states**

The store picks the state; the view only renders it.

| State | When | What changes |
| --- | --- | --- |
| Getting to know you | Before the profile reveal (under 5 active days or under 1,500 words) | No spider chart, training or upgrade. One large card: progress ring "Day 3 of 5", "820 of 1,500 words", and one light observation ("You ask a lot of questions, which helps collaboration"). The word of the day still shows. Strip: first chip is "Now". |
| Morning | Before today's review is ready | Row 5 moves to the top, under the strip; upgrade card in its morning form. Moments from today is hidden. |
| Evening | Today's review is ready | Layout as in the table above; upgrade card shows its result. |
| Quiet day | Evening, but no dictation today | Moments from today shows `EmptyState` "No talking today, see you tomorrow." The upgrade card says "This one carries over to tomorrow." |
| Week's end | A weekly check-in is ready | A slim `board` banner above the header: "Your week is ready" + "Open". It opens the Weekly check-in moment. |

## Other screens

Each screen starts with a `title` heading and one `callout` sentence that says what it is for.

### Profile

Your English across all 8 areas: where you stand and how far you've come.

- **Header:** level label in plain words ("Confident speaker, growing into polished") and "Measured since 1 Dec".
- **Large `SpiderChart`** (up to 440 pt).
- **Strengths first:** a row of the 2–3 highest areas, each with a short line ("Fluency 72: you speak smoothly").
- **All areas:** a list, training areas first. Each row: area name, score, change since start ("+16"), `Sparkline`, chevron. Opens Area detail.
- **Pronunciation:** a muted row at the end, "Coming later", not clickable.

**Area detail:** the area's aspects as horizontal bars (start → now), each with a status chip (Strong, Training, Coming up, Achieved) and 2 `QuoteBlock`s of the user's own sentences. Aspects per area:

| Area | Aspects |
| --- | --- |
| Grammar | tense, a / an / the, he / she + verb, plurals, small linking words |
| Vocabulary | range, precise words, natural word pairs, phrasal verbs |
| Articulation | sharper phrasing, saying more with less |
| Clarity | clear requests, getting to the point |
| Structure | connecting ideas, varied sentences |
| Politeness and tone | softening requests, right tone for the person, not too blunt or stiff |
| Fluency | pace, pauses, repeats |
| Global English | phrases international clients understand |

### Training

The training plan: what you're working on, what's next, what you've achieved.

- **Training now:** the Fix and Grow cards, larger than on Journey, each with days left in the cycle and the mastery `ProgressBar`.
- **Coming up:** the next 3–4 aspects in order, each with one reason ("You do this most" or "Clients notice this"). A "Swap into next pair" button on each.
- **Achieved:** a list with the date and before → after ("a / an / the · 7 slips a day → 1 · 12 Jan"). A small "Refresh" chip if one has slipped back.

**Aspect detail:** what it is in one line, the simple rule, 3–4 `QuoteBlock`s, practice lines with `PracticeMic`, and a Swift Charts line of the score over time with the start shown as a dashed rule.

### Words

The user's growing vocabulary. A segmented control at the top: **Upgrades** | **New words**.

| Tab | Upgrades | New words |
| --- | --- | --- |
| Up next | Plain phrases ranked by how often you say them, with a usage bar ("basically · 50") | (none) |
| Learning | Upgrades in practice, each with its next recall date | Words seen, not yet used |
| Owned | Upgrades you now use, with old → new counts ("basically 50 → 12") | Words the app heard you use |

Use three sections in one list (Up next, Learning, Owned), not nested tabs. Show the count of Owned at the top: "24 words and phrases are yours".

**Word detail:** your sentences with the old phrase, the better version for each context, meaning, `PracticeMic`, and where you've used it since.

### Evolution trail

The 18 animals across 6 worlds, drawn as one long path that scrolls sideways.

- Each world is a band with its own background tint and name (The ground, The meadow, The forest, The plains, Age of giants, The sky).
- Animals you've passed: solid, with the date and what you'd achieved by then ("Fox · first aspect achieved").
- Your animal: larger (160), `reward` ring, gently animated; "You are here".
- The next animal: a dashed outline with what it takes ("5 more active days").
- Further animals: dark silhouettes with "?", names hidden until the previous level is reached.
- Opens scrolled to the current animal.

## Moments

Moments are rare, full-window celebrations on the `boardSurface` background with `reward` text, like a teacher's chalkboard. Each has one large title in `display` style, a short body, and one primary button. Build one `MomentView` that takes a `Moment` value, plus a small view per kind for its middle content.

| Moment | When it shows | Middle content | Button |
| --- | --- | --- | --- |
| Welcome | First run, after Setup | Two lines on what the app does; one question "What do you do?" (a text field with suggestions: Designer, Engineer, Product manager, Marketer, Consultant). Sets the word-of-the-day profession. | Start talking |
| Profile reveal | Diagnosis complete | The first spider chart drawing in; strengths first; then the slips found, ranked, with the user's sentences; then "We'll fix a / an / the and grow politeness first, because…" | Start training (and a quieter "Swap one") |
| Upgrade complete | Evening, the upgrade was used in real work | The real sentence where it was used; "24 words and phrases are yours" | See tomorrow's at 9 AM |
| Aspect achieved | A training aspect meets its target | Before → after numbers; two sentences, then vs now; spider chart shape grows | Pick the next aspect |
| Level up | The animal reaches a new level | The old animal turns into the new one (1.2 s); "Your fox became a wolf. You're moving faster." | Keep going |
| New chapter | Every third level | A bigger version: the background changes to the new world; "Welcome to the plains. Your English is galloping now." | Explore the trail |
| Weekly check-in | Once a week | What improved, best upgrade of the week, words owned, this week's spider shape over last week's, "Your wolf ran 6 of 7 days"; continue or change the pair | Start next week |
| Refresh | An achieved aspect slips back | Gentle: "a / an / the is slipping a bit. 3 days of refresh." | Start refresh |

Rules: one moment at a time, queued in this priority order: Profile reveal, Aspect achieved, New chapter, Level up, Upgrade complete, Weekly check-in, Refresh. Each moment shows once, then is marked seen. Esc or a close button dismisses it; it never blocks the app.

## Growth animals

The user's growth is shown as an animal that gets bigger and faster, from an ant crawling to a dragon soaring: 18 levels in 6 worlds. Levels come from active days (days with at least one dictation, counted in total, not in a row); the last two worlds also need aspects achieved, so a flyer means real improvement.

| Level | Animal | World | Active days | Also needs |
| --- | --- | --- | --- | --- |
| 1 | Ant | The ground · crawling | 0 |  |
| 2 | Beetle | The ground | 2 |  |
| 3 | Frog | The ground | 4 |  |
| 4 | Mouse | The meadow · scurrying | 6 |  |
| 5 | Squirrel | The meadow | 8 |  |
| 6 | Rabbit | The meadow | 11 |  |
| 7 | Fox | The forest · trotting | 14 |  |
| 8 | Wolf | The forest | 18 |  |
| 9 | Deer | The forest | 23 |  |
| 10 | Zebra | The plains · galloping | 29 |  |
| 11 | Horse | The plains | 36 |  |
| 12 | Cheetah | The plains | 44 |  |
| 13 | Raptor | Age of giants · roaring | 54 | 2 aspects achieved |
| 14 | Triceratops | Age of giants | 65 | 2 aspects achieved |
| 15 | T-rex | Age of giants | 77 | 2 aspects achieved |
| 16 | Pterodactyl | The sky · soaring | 90 | 4 aspects achieved |
| 17 | Quetzalcoatlus | The sky | 110 | 4 aspects achieved |
| 18 | Dragon | The sky | 130 | 4 aspects achieved |

**Rules**

- **Never shrink.** Store the highest level reached; the shown level is never lower.
- **Streak is energy, not size.** Awake and moving if the user dictated today or yesterday; resting (eyes closed, still) after 2 or more missed days. It wakes on the next dictation.
- **Next-level bar:** "5 days to Deer". When a gate blocks it: "Achieve 2 aspects to become a Raptor".
- **Moments:** a level change triggers Level up; levels 4, 7, 10, 13 and 16 trigger New chapter instead.
- Put the table in code as one array (`GrowthLevels.swift`) so thresholds can be tuned in one place.

**Art**

- Final art: chalk-line drawings in `reward` cream on the board green, one consistent style, original drawings (no existing characters). Asset names `animal-01-ant` … `animal-18-dragon` in an `Animals` folder in `Assets.xcassets`, plus `world-1` … `world-6` backgrounds.
- Until the art exists: a placeholder that draws a circle with the level number and the animal's name, and uses the `pawprint` SF Symbol. The view uses the image if it exists, otherwise the placeholder, so art can be dropped in later without code changes.
- Locked animals: the same shape filled solid as a silhouette, with "?".

## Data models and mock data

All screens read one value, `DashboardSnapshot`, from an `@Observable DashboardStore`. The store gets it from a source that follows one protocol, so the mock and the real engine are interchangeable. Views never read files or the database themselves.

```swift
protocol DashboardSource { func load() async -> DashboardSnapshot }

enum JourneyState: String, Codable { case gettingToKnowYou, morning, evening, quietDay }
enum Area: String, Codable, CaseIterable { case grammar, vocabulary, articulation, clarity, structure, politeness, fluency, globalEnglish }
enum FocusKind: String, Codable { case fix, grow }

struct DashboardSnapshot: Codable {
    var userName: String
    var profession: String
    var journeyDay: Int              // days since the first dictation
    var activeDays: Int              // days with at least one dictation
    var streakDays: Int
    var lastActiveDate: Date?
    var state: JourneyState
    var weekReady: Bool
    var headline: String?            // "Your politeness and tone improved 26% in 3 weeks."
    var diagnosis: DiagnosisProgress?
    var stages: [JourneyStage]
    var areas: [AreaScore]           // 8, in Area order; empty before the reveal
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

The growth level is not stored in the snapshot: the store computes it from `activeDays`, the number of achieved aspects and the highest level reached (kept in `UserDefaults`).

**Mock data** (`MockDashboardSource`)

Provide five ready snapshots and a Debug menu (DEBUG builds only) in the dashboard window to switch between them:

| Mock | Shows |
| --- | --- |
| `.evening` | The wireframe: day 18, Wolf, Fix "a / an / the" 52 → 68, Grow "softening requests" 50 → 63, upgrade "getting out of office to buy something" → "stepping out for an errand" (used 2×), word "friction", 2 examples, 1,240 words, 6-day streak |
| `.morning` | The same, before practice: upgrade not started, no examples yet |
| `.gettingToKnowYou` | Day 3 of 5, 820 of 1,500 words, one observation, word of the day only |
| `.quietDay` | Evening with no dictation today |
| `.empty` | A brand-new user before any dictation |

Spider chart sample scores (start → now): Grammar 52 → 68, Vocabulary 64 → 70, Articulation 48 → 56, Clarity 60 → 66, Structure 55 → 60, Politeness and tone 50 → 63, Fluency 70 → 72, Global English 58 → 64.

**Where real data comes from** (step 13)

| Data | Source | Available now? |
| --- | --- | --- |
| journeyDay, activeDays, streakDays, wordsToday | Counted by the app from the `dictations` table in SQLite | Yes |
| state | Time of day, today's dictations, and whether today's feedback file exists | Yes |
| diagnosis, stages (early) | `progress/journey.json` and `feedback/YYYY-MM-DD.json` → `journey` | Yes |
| momentsToday | Latest feedback → `focus_items` (`said`, `better`, `why`, `dictation_id`) | Yes |
| wordOfDay | A word list bundled with the app (`WordsOfTheDay.json`, per profession), picked by date | Build in the app |
| areas, training, comingUp, achieved, headline | New engine fields | Not yet: hide those blocks until they exist |
| upgrade, vocabulary | New engine fields (upgrade bank) | Not yet: hide those blocks until they exist |

When a field is missing, hide its block or show the Getting to know you state. Never show an error on the dashboard; log it to the console instead.

## Build steps

Fifteen steps, in order. Plan each one, wait for approval, build it, make sure it compiles, then tell Ajmal exactly how to test it. Don't start the next step until he confirms.

1. **Design tokens and components.** `Theme.swift`, the colour assets (light and dark), and every component in Shared components with `#Preview`s. *Test:* open the previews; every component looks right in light and dark mode.
2. **Data layer with mocks.** `DashboardModels.swift`, `DashboardStore`, `MockDashboardSource` with the five mocks. *Test:* builds; a preview can render the `.evening` snapshot's greeting.
3. **Window and sidebar.** The dashboard window, sidebar, four sections with placeholder screens, "Open SpeechCoach" in the menu bar menu, Dock icon while open, and the DEBUG mock switcher. *Test:* the menu item opens one window at the front with a Dock icon; clicking sections switches screens; closing the window removes the Dock icon; dictation still works.
4. **Journey, evening state.** Header, journey strip, training card, upgrade card, word of the day, moments from today, footer, with a grey box where the spider chart will go. *Test:* with `.evening`, it matches the wireframe layout; narrowing the window stacks the two-column rows.
5. **Spider chart.** The `SpiderChart` component placed on Journey. *Test:* two shapes, highlighted training axes, hover tooltip, clicking an axis opens Profile, dark mode, VoiceOver reads the areas.
6. **Journey states.** Morning, Getting to know you, Quiet day, Week's end banner, and the `.empty` mock. *Test:* switch each mock from the Debug menu; each matches the five-states table.
7. **Profile and Area detail.** *Test:* strengths show first; each area opens its detail with aspect bars and examples; Pronunciation shows as "Coming later".
8. **Training and Aspect detail.** *Test:* Training now, Coming up with swap buttons, Achieved list; an aspect opens its detail with the score chart.
9. **Words and Word detail.** *Test:* Upgrades and New words segments; Up next, Learning and Owned sections; the owned count; a word opens its detail.
10. **Growth animals.** `GrowthLevels.swift`, the level logic (never shrink, gates, energy), `AnimalBadge` placeholders, the Journey header and sidebar badge, and the Evolution trail. *Test:* with mock active days 18, the user is Level 8 Wolf, "5 days to Deer"; with 60 active days and 1 aspect achieved, the user stays at Cheetah and sees the gate message; the trail opens scrolled to the current animal.
11. **Moments.** `MomentView` and each kind, the queue and "seen" flags. *Test:* trigger each moment from the Debug menu; each shows once; Esc closes it; New chapter replaces Level up at levels 4, 7, 10, 13 and 16.
12. **Practice mic.** A practice mode on the existing transcriber; plan it first. *Test:* saying a sentence with the upgrade phrase fills a dot; nothing appears in History; nothing is pasted; normal dictation still works exactly as before.
13. **Real data.** `EngineDashboardSource` reading SQLite and the engine's files, as in the data source table; blocks without data are hidden; replace the Recap menu item with "Open SpeechCoach". *Test:* real word counts, active days and streak appear; real examples from the latest feedback show in Moments from today; with the engine folder renamed, the dashboard still opens without errors.
14. **Notifications.** Morning "Today's upgrade" at 9 AM (only after the reveal), evening "Your day is ready" after the review, "Your profile is ready" and "Your week is ready". Tapping each opens the right screen and state. *Test:* fire each from the Debug menu; each opens the right place.
15. **Polish pass.** Keyboard navigation (sidebar with arrow keys, ⌘1–4 for sections), VoiceOver labels, contrast in both modes, Reduce Motion, and a 960 × 640 window. *Test:* use the dashboard with only the keyboard, then with VoiceOver on.

## Definition of done and decisions

The dashboard is done when every box below is ticked.

- [ ] "Open SpeechCoach" opens one dashboard window at the front, with a Dock icon only while it is open
- [ ] Journey shows all five states correctly from the mocks, and the real data after step 13
- [ ] Profile, Training and Words each open their detail pages, and every detail page has a way back
- [ ] The spider chart shows both shapes, highlights the two training areas and opens an area on click
- [ ] The growth animal follows the 18-level table, never shrinks, and rests after 2 missed days
- [ ] Every moment shows once, in priority order, and closes with Esc
- [ ] The practice mic fills the dots and never saves or pastes anything
- [ ] No screen mentions the engine, Claude, reviews, files or technical errors
- [ ] Light and dark mode both meet 4.5:1 text contrast; no red anywhere
- [ ] Works with keyboard only, with VoiceOver, with Reduce Motion, and at 960 × 640
- [ ] Dictation, polish, paste, History and the evening review behave exactly as before

**Decisions already made**

| Question | Decision |
| --- | --- |
| Navigation names | Journey, Profile, Training, Words (no "My") |
| Dock icon | Shown only while the dashboard window is open |
| Training | One Fix and one Grow at a time; a pair runs until achieved, at most 2 weeks |
| Swapping | The user can swap an aspect into the next pair, not the current one |
| Word of the day | A list bundled with the app, per profession, picked by date; start with 60 words for designers |
| Kudos timing | In the evening only; the mic pill never shows coaching |
| Morning notification | 9 AM, only after the profile reveal |
| Growth | Active days in total, never shrink; streak only changes the animal's energy |
| Recap window | Replaced by Journey at step 13 |
| History | Kept in the menu bar menu, not in the dashboard |
| Privacy | Setup currently says "Everything stays on this Mac". Change it to say dictation and polish stay on the Mac, and the evening review sends that day's text to Anthropic through Claude Code (can be turned off in Settings). Say the same in the Welcome moment. |
