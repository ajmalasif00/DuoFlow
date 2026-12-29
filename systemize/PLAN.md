# Plan · SpeechCoach · 2026-12-17

Status: **done** (2026-12-18). Approved by Ajmal. No git commits, as asked.

## 1 · Decisions
| Question | Answer |
|---|---|
| Brands | One |
| Appearances | Light and dark (already in the app) |
| Tiers | Two: base → semantic |
| Apple's colours and text styles | Stay where they are |
| Names | Existing `Theme` names stay. No renames. |
| Base colour format | HSL with hex, the hex keeps the exact value (skill default) |
| Scope | The whole app, including the older windows |
| Same look | Exactly the same. No merges. |
| Pace | One go |
| Git | No commits and no branch (Ajmal, 2026-12-17). Safety copy: `../SpeechCoach-backup-2026-12-17` |

### Conflicts with `dashboard-build-brief.md`
1. "Put every token in one file, `DesignSystem/Theme.swift`". With two tiers, tokens are edited in `tokens/*.json`, and the theme file is generated. Proposed wording: "Every token lives in `tokens/`. Run `node scripts/build-tokens.mjs` after editing. Never edit `Theme.generated.swift` by hand."
2. "History and Settings stay as they are". The whole-app scope edits their code, but their look and behaviour stay the same.
3. "No red anywhere". The recording dot and the word comparison use red today. Same look means they stay red.

Not touched: `HotkeyMonitor`, `Transcriber`, `Polisher`, `Paster`, `Database`, `Exporter`, `Reviewer`.

## 2 · Files
```
tokens/base.tokens.json             raw colours, sizes, fonts, times
tokens/semantic.tokens.json         space, radius, stroke, opacity, fonts, durations
tokens/semantic.light.tokens.json   14 colour roles, light
tokens/semantic.dark.tokens.json    14 colour roles, dark
tokens/tokens.config.json
scripts/build-tokens.mjs, scripts/check-raw-values.mjs
SpeechCoach/DesignSystem/Theme.generated.swift   generated
SpeechCoach/DesignSystem/Tokens.xcassets         generated
SpeechCoach/DesignSystem/Theme+Motion.swift      by hand: the existing Motion functions
SpeechCoach/DesignSystem/Theme+Styles.swift      by hand: dashes, status colours, label style
```
Removed once the generated files match: `DesignSystem/Theme.swift` and `Assets.xcassets/Theme`.

```json
{
  "theme": "Theme",
  "swift": "SpeechCoach/DesignSystem/Theme.generated.swift",
  "catalog": "SpeechCoach/DesignSystem/Tokens.xcassets",
  "layers": [
    { "file": "base.tokens.json", "tier": "base" },
    { "file": "semantic.tokens.json", "tier": "semantic" },
    { "file": "semantic.light.tokens.json", "tier": "semantic", "group": "mode", "option": "light" },
    { "file": "semantic.dark.tokens.json", "tier": "semantic", "group": "mode", "option": "dark" }
  ]
}
```
Contrast pairs are added for every text and background pair in use.

## 3 · Value map
Existing tokens (14 colours, 11 fonts, 8 spaces, 2 radii, `hitArea`) keep their names and values.

### Values that already have a token
| Value | Token |
|---|---|
| spacing 4, 8, 12, 20, 24 | `Space.xxs`, `xs`, `s`, `l`, `xl` |
| padding -4 (focus ring) | `-Theme.Space.xxs` |
| font 14 semibold (close button) | `Fonts.headline` |

### New tokens
| Value | Base | Token | Used for |
|---|---|---|---|
| 1 | `size.1` | `Space.edge` | Room for the journey strip's outline |
| 2 | `size.2` | `Space.tight` | Title and detail stacks |
| 3 | `size.3` | `Space.tag` | Focus tag, history rows |
| 5 | `size.5` | `Space.chip` | Chip padding, chip icon gap, chart tooltip |
| 6 | `size.6` | `Space.snug` | Small stacks |
| 10 | `size.10` | `Space.cozy` | Chip sides, training card, word comparison |
| 14 | `size.14` | `Space.pill` | Live pill sides |
| 22 | `size.22` | `Space.section` | Recap sections |
| 2 | `size.2` | `Radius.swatch` | Chart legend |
| 6 | `size.6` | `Radius.chip` | Word chips in History |
| 8 | `size.8` | `Radius.panel` | Grey panels in older windows |
| 1 / 1.5 / 2 / 3 / 4 / 10 | `size.*` | `Stroke.thin` / `medium` / `regular` / `strong` / `heavy` / `ring` | Lines and rings |
| 0.8 / 0.6 | `alpha.80` / `alpha.60` | `Opacity.pressed` / `pressedQuiet` | Pressed buttons |
| 0.08 | `alpha.8` | `Opacity.panel` | Grey panels, word chips |
| 0.12 | `alpha.12` | `Opacity.chartFill` | Spider chart |
| 0.18 | `alpha.18` | `Opacity.flagFill` | Unsure words in History |
| 0.6 | `alpha.60` | `Opacity.line` | Unsure word outline, trail path |
| 0.22 | `alpha.22` | `Opacity.diffFill` | Word comparison |
| 0.35 | `alpha.35` | `Opacity.artwork` | World picture behind a moment |
| 0.5 | `alpha.50` | `Opacity.muted` | Sidebar animal ring, trail |
| 0.75 | `alpha.75` | `Opacity.supporting` | Welcome text |
| 10 bold / 11 semibold | `font.*` | `Fonts.iconSmall` / `Fonts.icon` | Ticks / arrows and chevrons |
| 13 medium | `font.*` | `Fonts.pill` | Live pill |
| 17 semibold serif | `font.*` | `Fonts.appName` | Sidebar name |
| 26 | `font.*` | `Fonts.trailSymbol` | Evolution trail |
| 0.88 | `size.0-88` | `Tracking.label` | Uppercase labels (11 × 0.08) |
| 0.2 / 0.3 / 0.35 / 0.8 / 1.2 / 1.4 s | `time.*` | `Durations.fade` / `celebrateFade` / `change` / `draw` / `celebrate` / `breathe` | Motion |

### By hand, in `Theme+Styles.swift`
| Value | Name |
|---|---|
| dash 3,3 / 2,8 / 5,5 | `Theme.Dash.outline` / `path` / `upcoming` |
| `.red` / `.green` / `.orange` | `Theme.Status.recording`, `removed` / `added`, `good` / `attention` |

The status colours keep pointing at Apple's own red, green and orange. A hex value would not adapt the same way.

### Staying as they are
Apple's roles, window sizes, chart and row sizes, and size maths in `AnimalBadge` (`size * 0.2`).

## 4 · Merges
None. "Exactly the same" was chosen.

## 5 · Components
| New | Replaces | Files |
|---|---|---|
| `Hairline` | 1 pt divider | QuoteBlock, ProfileView, TrainingView, WordsView |
| `CardList` | Rows in a card | TrainingView (twice), WordsView; ProfileView keeps its extra line before "Pronunciation" |
| `RowChevron` | Row arrow | ProfileView, WordsView |
| `sectionLabelText()` text modifier | Font and tracking pair | SectionLabel, FocusTag |
| `.panelBackground()` | Grey rounded panel | RawPolishedView, RecapView |

Existing components are only rewired to tokens. `StateChip` and `JourneyStrip` stay separate, because their fonts and padding differ. New components go in `Dashboard/Components/` and into `ComponentGallery`.

## 6 · Steps
- [x] 0. Full local copy of the project, checked against the original
- [x] 1. Save "before" pictures, made in a temporary copy with sample data
- [x] 2. Token files and build
- [x] 3. Swap in the generated theme, build, compare pictures
- [x] 4. Components
- [x] 5. Replace values in the dashboard, then in the older windows
- [x] 6. Verify: build, raw value check, contrast, pictures after vs before
- [x] 7. `systemize/README.md` and handover

The running copy of SpeechCoach is never quit or replaced. Nothing is committed to git.

## 7 · Known before starting
- Contrast: `started` on `card`, light mode, is 2.78:1 (guide: 3:1). Reported, not changed.
- The live pill uses glass, which can't be checked with off-screen pictures. It needs a look by eye.
- Dictation is not tested by this run. Ajmal tests it at the end.

## 8 · Results (2026-12-18)
1. `node scripts/build-tokens.mjs --check`: generated files up to date. Contrast: 27 of 28 pairs pass; `started` on `card`, light, 2.78:1 (needs 3), not changed. `textTertiary` on `rewardSurface` (dark 3.92:1) was taken out of the check: the app never puts that text there.
2. `node scripts/check-raw-values.mjs SpeechCoach --ignore DesignSystem/`: 0 raw values (67 Apple roles and 70 layout sizes stay, as decided).
3. Build: the old and the new app both build with 0 errors and the same single warning (about Xcode's build architectures, not this work).
4. Pictures, 28 screens × light and dark: 48 of 56 are pixel-identical to before. 6 differ only around the moving animal, by as much as two "before" runs differ from each other. The gallery differs because the new pieces were added to it; the old pieces look the same.
5. No base tokens in Swift. The hand-written files hold only dash patterns and Apple's own red, green and orange.
6. Colours: all 14 × 2 values in the new catalog equal the old ones.
7. Unchanged: HotkeyMonitor, Transcriber, Polisher, Paster, Database, Exporter, Reviewer, AppState, MenuContent, SpeechCoachApp.

Not tested: dictation itself, the glass pill on screen, Settings and the full History and Recap windows with real data (their parts were drawn with sample data), Increase Contrast, clicking and keyboard use.
