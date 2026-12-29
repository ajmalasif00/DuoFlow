# SpeechCoach design system

## How it fits together
```
tokens/base.tokens.json            raw values: colours (hex), sizes, fonts, times
        │  referenced by
        ▼
tokens/semantic*.tokens.json       names the app uses: board, textPrimary, Space.m, Fonts.title…
        │  node scripts/build-tokens.mjs
        ▼
SpeechCoach/DesignSystem/Theme.generated.swift   Theme.Colors.board, Theme.Space.m …
SpeechCoach/DesignSystem/Tokens.xcassets          the 14 colours, light and dark
        +  Theme+Motion.swift, Theme+Styles.swift  written by hand (animations, dashes, Apple's status colours)
        ▼
Views and components                               only ever use Theme.…
```
Base values never reach Swift, so a view can't use a raw colour by accident.

## Where things live
| What | File |
|---|---|
| Colours, light | `tokens/semantic.light.tokens.json` |
| Colours, dark | `tokens/semantic.dark.tokens.json` |
| Spacing, corners, lines, opacity, fonts, durations | `tokens/semantic.tokens.json` |
| The raw values behind them | `tokens/base.tokens.json` |
| Contrast pairs to check | `tokens/tokens.config.json` |
| Animations, dash patterns, red/green/orange | `SpeechCoach/DesignSystem/Theme+Motion.swift`, `Theme+Styles.swift` |
| Shared pieces | `SpeechCoach/Dashboard/Components/` (all shown in `ComponentGallery`) |

## Everyday tasks
**Change a colour.** Edit its hex in `base.tokens.json`, or point the role at another base colour in the light or dark file. Run the build. Read the contrast report.

**Add a colour.** Add the raw value to `base.tokens.json`, then the role to *both* `semantic.light` and `semantic.dark` with the same name. Run the build. Use it as `Theme.Colors.yourName`. Add a contrast pair if text sits on it.

**Add a size or font.** Add it to `semantic.tokens.json`, pointing at a base value (add that first if it's new). Run the build.

**Add a component.** One view per file in `Dashboard/Components/`, with a `#Preview` using `PreviewPair`. Give it parameters for content and variants only, never for colours or sizes. Add it to `ComponentGallery`.

## Commands (run in the SpeechCoach folder, in Terminal)
```
node scripts/build-tokens.mjs            rebuild the theme after editing tokens/
node scripts/build-tokens.mjs --check    is the theme up to date? (changes nothing)
node scripts/check-raw-values.mjs SpeechCoach --ignore DesignSystem/    any hardcoded values left?
```
If a number really must stay in a view (a window size, a chart height), the checker skips layout sizes already. For anything else, add `// token-ok: <reason>` at the end of the line.

## Still open
- The dashed "when you started" line is 2.78:1 on cards in light mode (guideline 3:1). A slightly darker `grey.400` would fix it; it's your call.
- The brief says "no red anywhere", but the recording dot and the word comparison still use Apple's red.
- Increased-contrast colours don't exist yet. They can be added as two more token files.
- Clicking the evening "recap is ready" notification doesn't seem to open anything (found during the scan, not changed).
