# Scan

Read only. Don't format, build into the project, or change any file except `systemize/AUDIT.md`.

## 1 · Project

- **Rules:** `CLAUDE.md`, briefs and handoff notes in the root. Copy out anything about design, files not to touch and how to work.
- **Git:** branch and uncommitted changes.
- **Setup:** platform and minimum version, targets, and whether it is an app or a Swift package. Look in `project.pbxproj`, `project.xcproj` (newer Xcode) or `Package.swift`.
- **How files join the target:** a synchronised folder (new files are picked up by themselves) or a file list (each new file must be added in Xcode). In `project.pbxproj`, search for `PBXFileSystemSynchronizedRootGroup`; in `project.xcproj`, for `"kind": "folder"`.
- **Screens:** windows, scenes, tabs and main views. Count the files that contain `View`.
- **UIKit or AppKit** screens: list them. Tokens reach them through `UIColor(Theme.Colors.x)` or `NSColor(Theme.Colors.x)`.

## 2 · Tokens that already exist

Many apps have a start: `Theme.swift`, `Color+Extensions.swift`, named colours in an asset catalog. Look before you invent.

- List every name, its value in each appearance, and how often it is used.
- Note colours or fonts defined in a theme but never used, and values that repeat under two names.
- Note which screens use the theme and which don't. Often the newest ones do and the first ones don't.

```bash
grep -rhoE "Theme\.[A-Za-z]+(\.[A-Za-z]+)*" --include="*.swift" . | sort | uniq -c | sort -rn
```

Swap `Theme` for the project's own name.

## 3 · Values

Run the checker from this skill's folder. `--ignore` skips the files where tokens are defined.

```bash
node <skill folder>/scripts/check-raw-values.mjs <app folder> --ignore DesignSystem/ --audit
```

It prints ready-made tables for `AUDIT.md`, in three kinds:

| Kind | What | What to do |
|---|---|---|
| raw | Colours, fonts, spacing, radius, strokes, opacity, durations | Needs a token |
| system | `.secondary`, `.caption`, materials | Follow the interview answer |
| layout | Fixed widths and heights | Leave, unless the same size repeats on purpose (icon sizes, row heights) |

It reads line by line. Open the files with the most hits and look for what it can't see: values split over several lines, constants at the top of a file (`private let gap = 14`), and maths such as `size * 0.4`. Also check `.red`-style hits: one may be an enum case of the app's own.

Plain `.padding()` and stacks without a `spacing:` use Apple's own spacing. That is not a raw value. Leave it: a fixed number would change the look.

## 4 · Cluster

- Colours: group values whose hue is within 4°, saturation within 4 points and lightness within 3 points. Suggest the most used one as the keeper.
- Sizes: group values 1 pt apart (5 and 6, 13 and 14). Keeper = the most used.
- Ramps: same hue, different lightness → one ramp.
- A colour's light and dark values are a pair, never a near-duplicate of each other.
- Clusters are proposals only. They go into `PLAN.md` as "approve / reject" lines.

## 5 · Patterns

Find UI that repeats with small differences: buttons, chips, cards, rows with dividers, empty states, section labels. For each, note the files, the variants you see and whether a component already exists that could cover it.

## AUDIT.md template

```markdown
# Audit · <project> · <date>

## Project
Platform and version · targets · how files join the target · screens (n) · view files (n) · UIKit/AppKit screens
Rules from the project's own docs: …
Uncommitted work: …

## Size
Small / medium / large, because …. Recommendation: one go / phases.

## Existing tokens
| Name | Light | Dark | Uses |
Screens that use them: … Screens that don't: …

## Raw values
(tables from check-raw-values.mjs --audit, plus a "Guess: token" column)

## System roles
| Role | Uses | Where | Keep? |

## Near-duplicates
| Keep | Merge in | Uses affected |

## Component candidates
| Pattern | Files | Variants seen | Existing component |

## Notes
Anything odd: unused tokens, two themes, colours set from UIKit or AppKit, constants hidden in views.
```
