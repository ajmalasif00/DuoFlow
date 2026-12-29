# Audit · SpeechCoach · 2026-12-17

Read-only scan. No app file was changed.

## Project
- macOS app, SwiftUI, one target, minimum macOS 26.6.
- The `SpeechCoach` folder is synchronised: new files in it join the app by themselves.
- 52 files contain views or styles. 43 files use `Theme`.
- Rules from `dashboard-build-brief.md`: every token in `DesignSystem/Theme.swift`; no third-party packages; never change the dictation pipeline; one step at a time; History and Settings stay as they are; Journey replaces Recap.
- Uncommitted work on `main`: 4 changed Swift files, plus the whole dashboard, design system and colour assets. Not decided yet.

## Size
Medium: 52 view files and 60 unique raw values (129 uses). Recommendation: phases.

| Area | Unique | Uses |
|---|---|---|
| Dashboard | 35 | 74 |
| Older windows (History, Recap, Raw/Polished, Setup, Settings, pill) | 29 | 55 |

## Interview so far
One brand · light and dark · two tiers (base → semantic) · Apple's styles stay · current `Theme` names stay.

## Existing tokens
| Name | Uses |
|---|---|
| `Theme.Colors.board` | 38 |
| `Theme.Space.s` | 27 |
| `Theme.Fonts.caption` | 22 |
| `Theme.Colors.textTertiary` | 22 |
| `Theme.Colors.textSecondary` | 22 |
| `Theme.Space.xs` | 21 |
| `Theme.Colors.reward` | 21 |
| `Theme.Space.m` | 20 |
| `Theme.Space.l` | 20 |
| `Theme.Fonts.callout` | 20 |
| `Theme.Fonts.headline` | 15 |
| `Theme.Fonts.phrase` | 13 |
| `Theme.Fonts.body` | 13 |
| `Theme.Colors.hairline` | 13 |
| `Theme.Colors.textPrimary` | 11 |
| `Theme.hitArea` | 10 |
| `Theme.Fonts.quote` | 10 |
| `Theme.Space.xxs` | 9 |
| `Theme.Colors.onReward` | 6 |
| `Theme.Colors.onBoard` | 6 |
| `Theme.Space.xl` | 5 |
| `Theme.Colors.onRewardFill` | 5 |
| `Theme.Colors.background` | 5 |
| `Theme.Space.xxl` | 4 |
| `Theme.Fonts.title` | 4 |
| `Theme.Fonts.display` | 3 |
| `Theme.Colors.started` | 3 |
| `Theme.Colors.card` | 3 |
| `Theme.Colors.boardSurface` | 3 |
| `Theme.Space.screenVertical` | 2 |
| `Theme.Radius.inner` | 2 |
| `Theme.Radius.card` | 2 |
| `Theme.Motion.change` | 2 |
| `Theme.Fonts.sectionLabel` | 2 |
| `Theme.Fonts.score` | 2 |
| `Theme.Motion.celebrate` | 1 |
| `Theme.Fonts.greeting` | 1 |
| `Theme.Colors.rewardSurface` | 1 |

Every screen in the dashboard uses the theme. None of the older windows do.

### colour assets (15)
| Asset | Appearance | Value | Space |
|---|---|---|---|
| AccentColor | any | not set |  |
| Theme/background | any | #f6f4ee | srgb |
| Theme/background | dark | #121714 | srgb |
| Theme/board | any | #2f4f3e | srgb |
| Theme/board | dark | #8fc4a6 | srgb |
| Theme/boardSurface | any | #2f4f3e | srgb |
| Theme/boardSurface | dark | #1c2e25 | srgb |
| Theme/card | any | #ffffff | srgb |
| Theme/card | dark | #1b211d | srgb |
| Theme/hairline | any | #d9d6cc | srgb |
| Theme/hairline | dark | #2c342f | srgb |
| Theme/onBoard | any | #fce8a7 | srgb |
| Theme/onBoard | dark | #1c2e25 | srgb |
| Theme/onReward | any | #2f4f3e | srgb |
| Theme/onReward | dark | #fce8a7 | srgb |
| Theme/onRewardFill | any | #2f4f3e | srgb |
| Theme/onRewardFill | dark | #2f4f3e | srgb |
| Theme/reward | any | #fce8a7 | srgb |
| Theme/reward | dark | #fce8a7 | srgb |
| Theme/rewardSurface | any | #fce8a7 | srgb |
| Theme/rewardSurface | dark | #3a3422 | srgb |
| Theme/started | any | #9a9c95 | srgb |
| Theme/started | dark | #6f726b | srgb |
| Theme/textPrimary | any | #1f2a24 | srgb |
| Theme/textPrimary | dark | #edebe3 | srgb |
| Theme/textSecondary | any | #4a4f49 | srgb |
| Theme/textSecondary | dark | #b4b6ae | srgb |
| Theme/textTertiary | any | #5e625c | srgb |
| Theme/textTertiary | dark | #8f928a | srgb |

## Raw values · dashboard
| Kind | Value | Uses | Files |
|---|---|---|---|
| font | `.system(size: 11, weight: .semibold)` | 3 | ProfileView.swift, QuoteBlock.swift, WordsView.swift |
| font | `.system(size: 10, weight: .bold)` | 2 | JourneyStrip.swift, StateChip.swift |
| font | `.system(size: 26)` | 1 | EvolutionTrailView.swift |
| font | `.system(size: 14, weight: .semibold)` | 1 | MomentView.swift |
| font | `.system(size: 17, weight: .semibold, design: .serif)` | 1 | SidebarView.swift |
| motion | `duration: 1.4` | 1 | AnimalBadge.swift |
| motion | `duration: 0.2` | 1 | SpiderChart.swift |
| motion | `duration: 0.8` | 1 | SpiderChart.swift |
| opacity | `.opacity(0.5)` | 2 | EvolutionTrailView.swift, SidebarView.swift |
| opacity | `.opacity(0.12)` | 1 | SpiderChart.swift |
| opacity | `.opacity(0.6)` | 1 | EvolutionTrailView.swift |
| opacity | `.opacity(0.35)` | 1 | MomentView.swift |
| opacity | `.opacity(0.75)` | 1 | WelcomeContent.swift |
| radius | `cornerRadius: 2` | 1 | SpiderChart.swift |
| spacing | `spacing: 6` | 11 | EmptyState.swift, JourneyHeader.swift, PracticeMic.swift, ProgressBar.swift, QuoteBlock.swift, ScoreDelta.swift, SpiderChart.swift, UpgradeCard.swift |
| spacing | `spacing: 2` | 9 | EvolutionTrailView.swift, GettingToKnowYouCard.swift, SidebarView.swift, TrainingView.swift, UpgradeCard.swift, WordsView.swift |
| spacing | `.padding(.vertical, 6)` | 2 | JourneyStrip.swift, WelcomeContent.swift |
| spacing | `.padding(.vertical, 5)` | 2 | SpiderChart.swift, StateChip.swift |
| spacing | `.padding(.vertical, 3)` | 1 | FocusTag.swift |
| spacing | `.padding(1)` | 1 | JourneyStrip.swift |
| spacing | `spacing: 5` | 1 | JourneyStrip.swift |
| spacing | `.padding(.horizontal, 10)` | 1 | StateChip.swift |
| spacing | `.padding(6)` | 1 | EvolutionTrailView.swift |
| spacing | `spacing: 10` | 1 | TrainingNowCard.swift |
| spacing | `.padding(-4)` | 1 | SidebarView.swift |
| stroke | `lineWidth: 2` | 6 | AspectDetailView.swift, EvolutionTrailView.swift, SidebarView.swift, Sparkline.swift, SpiderChart.swift |
| stroke | `dash: [3, 3]` | 5 | AspectDetailView.swift, JourneyStrip.swift, SpiderChart.swift, StateChip.swift |
| stroke | `lineWidth: 1.5` | 4 | AspectDetailView.swift, SpiderChart.swift, UpgradeCard.swift |
| stroke | `lineWidth: 1` | 2 | JourneyStrip.swift, StateChip.swift |
| stroke | `lineWidth: 10` | 2 | GettingToKnowYouCard.swift |
| stroke | `dash: [2, 8]` | 1 | EvolutionTrailView.swift |
| stroke | `lineWidth: 4` | 1 | EvolutionTrailView.swift |
| stroke | `dash: [5, 5]` | 1 | EvolutionTrailView.swift |
| stroke | `lineWidth: 3` | 1 | LevelChangeContent.swift |
| text spacing | `.tracking(11 * 0.08)` | 2 | FocusTag.swift, SectionLabel.swift |

Not seen by the checker: press opacity 0.8 and 0.6 in `ButtonStyles.swift`; label size 96 × 32 and gap 16 in `SpiderChart.swift`; proportional sizes in `AnimalBadge.swift` (leave as maths).

## Raw values · older windows
| Kind | Value | Uses | Files |
|---|---|---|---|
| colour | `.orange` | 4 | HistoryView.swift, RecapView.swift |
| colour | `.green` | 3 | RawPolishedView.swift, RecapView.swift, SetupView.swift |
| colour | `.red` | 2 | LivePill.swift, RawPolishedView.swift |
| colour | `Color.orange` | 1 | HistoryView.swift |
| font | `.system(size: 13, weight: .medium)` | 1 | LivePill.swift |
| opacity | `.opacity(0.08)` | 3 | HistoryView.swift, RawPolishedView.swift, RecapView.swift |
| opacity | `.opacity(0.18)` | 1 | HistoryView.swift |
| opacity | `.opacity(0.6)` | 1 | HistoryView.swift |
| opacity | `.opacity(0.22)` | 1 | RawPolishedView.swift |
| radius | `cornerRadius: 6` | 2 | HistoryView.swift |
| radius | `cornerRadius: 8` | 2 | RawPolishedView.swift, RecapView.swift |
| spacing | `spacing: 8` | 5 | HistoryView.swift, LivePill.swift, RecapView.swift, SettingsView.swift |
| spacing | `spacing: 6` | 5 | HistoryView.swift, RawPolishedView.swift, RecapView.swift |
| spacing | `.padding(24)` | 3 | HistoryView.swift, RecapView.swift, SetupView.swift |
| spacing | `spacing: 2` | 3 | HistoryView.swift, RecapView.swift, SetupView.swift |
| spacing | `spacing: 24` | 2 | HistoryView.swift, RecapView.swift |
| spacing | `spacing: 12` | 2 | RawPolishedView.swift, SetupView.swift |
| spacing | `.padding(12)` | 2 | RecapView.swift |
| spacing | `spacing: 4` | 2 | RecapView.swift, SetupView.swift |
| spacing | `spacing: 3` | 1 | HistoryView.swift |
| spacing | `.padding(.vertical, 3)` | 1 | HistoryView.swift |
| spacing | `.padding(.horizontal, 8)` | 1 | HistoryView.swift |
| spacing | `.padding(.vertical, 4)` | 1 | HistoryView.swift |
| spacing | `.padding(.horizontal, 14)` | 1 | LivePill.swift |
| spacing | `.padding(.vertical, 8)` | 1 | LivePill.swift |
| spacing | `.padding(10)` | 1 | RawPolishedView.swift |
| spacing | `spacing: 22` | 1 | RecapView.swift |
| spacing | `spacing: 20` | 1 | SetupView.swift |
| spacing | `minLength: 12` | 1 | SetupView.swift |

### Apple roles

#### font (6 unique)
| Value | Uses | Files |
|---|---|---|
| `.caption` | 14 | HistoryView.swift, RawPolishedView.swift, RecapView.swift, SettingsView.swift |
| `.headline` | 5 | HistoryView.swift, RecapView.swift, SetupView.swift |
| `.callout` | 4 | HistoryView.swift, RecapView.swift |
| `.title3` | 4 | HistoryView.swift, RecapView.swift |
| `.title2` | 4 | RecapView.swift, SetupView.swift |
| `.caption2` | 1 | HistoryView.swift |

#### colour (6 unique)
| Value | Uses | Files |
|---|---|---|
| `.secondary` | 27 | HistoryView.swift, LivePill.swift, RawPolishedView.swift, RecapView.swift +2 |
| `Color.secondary` | 3 | HistoryView.swift, RawPolishedView.swift, RecapView.swift |
| `.tertiary` | 2 | RecapView.swift |
| `.primary` | 1 | LivePill.swift |
| `.accentColor` | 1 | RecapView.swift |
| `.tint` | 1 | SetupView.swift |

#### material (1 unique)
| Value | Uses | Files |
|---|---|---|
| `.glassEffect` | 1 | LivePill.swift |

## Near-duplicates (proposals only, dashboard)
| Keep | Merge in |
|---|---|
| spacing 6 | 5 |
| stroke 2 | 1.5 |
| press opacity 0.8 | 0.6 |

Spacing 10 and the 12 pt token are 2 pt apart, so they are not treated as near-duplicates. With "exactly the same", none of these are merged.

## Component candidates
| Pattern | Files | Existing component |
|---|---|---|
| Hairline divider (`Rectangle` 1 pt) | QuoteBlock, ProfileView, TrainingView, WordsView | none → `Hairline` |
| List inside a card, rows divided by hairlines | ProfileView, TrainingView (twice), WordsView | none → `CardList` |
| Row chevron, 11 semibold | ProfileView, WordsView | none → `RowChevron` |
| Capsule chip: outline, filled, dashed | StateChip, JourneyStrip | `StateChip`; padding and font differ, so share only the capsule background |
| Uppercase label with 0.08 em tracking | SectionLabel, FocusTag | share one text style |

ProfileView draws a hairline after every row, because "Pronunciation" follows; the others draw it between rows. Keep both behaviours.

## Notes
- Contrast: `started` on `card` in light mode is 2.78:1, below the 3:1 guide for graphics. It is the dashed "when you started" line. Not changed.
- `onBoard` and `onRewardFill` exist in the theme but not in the brief's colour table.
- `Theme.Motion` functions can't be generated; they move to a hand-written extension.
