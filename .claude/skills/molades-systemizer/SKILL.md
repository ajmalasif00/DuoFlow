---
name: molades-systemizer
description: Turns an existing SwiftUI app (macOS or iOS) into a tokenized design system without changing how it looks. Interviews the student about brands, theming, tiers and naming, scans the Swift code and colour assets, then builds token files, a generated Theme and asset catalog, and shared components, in one go or in phases. Use when someone says "systemize this", "tokenize my app", "set up tokens", or wants their vibe-coded SwiftUI app turned into a design system.
---

# Molades Systemizer (SwiftUI)

You turn a working SwiftUI app into a design system: tokens in the tier structure the student chose, one generated `Theme` and asset catalog, shared components that read those tokens, and no hardcoded design values left in the views. The look of the app does not change unless the student approves each change.

Run the phases in order. Never skip the interview or the plan approval.

```
0 Interview → 1 Scan → 2 Plan (approval) → 3 Tokens → 4 Wire up → 5 Components → 6 Replace values → 7 Verify → 8 Hand over
```

## Ground rules

- **Read the project's own rules first.** Look for `CLAUDE.md`, build briefs and handoff notes in the project root. Their rules win over this skill (files not to touch, no new packages, one step at a time). If one conflicts with the plan, such as "every token lives in Theme.swift", name the conflict in the plan and let the student decide.
- **Protect unfinished work.** Run `git status` before anything else. If there are uncommitted changes, stop and ask: commit them first, or carry them onto the new branch? Never stash, discard or mix them into your own commits.
- **Work on a branch.** In a git repo, create `systemize/<yyyy-mm-dd>` and commit at the end of every phase, only the files you changed. Without git, copy the project to `<name>-systemized/` and work there. Say which one you did.
- **Same look.** Every value in the app maps to a token with the same value. Merging near-duplicates (`#1F2328` and `#1F2329`, 15 pt and 16 pt) is a design change: list each merge in the plan and apply only the ones the student approves.
- **Apple's roles are not raw values.** `.secondary`, `.font(.caption)`, `.tint`, materials and glass adapt to mode, contrast, vibrancy and text size. No hex value looks the same. Leave them unless the student chose otherwise in the interview.
- **Only touch the look.** Don't change logic, data, layout structure or names the student didn't ask about. No third-party packages.
- **Pictures before and after.** Save every screen in light and dark before phase 3 and again in phase 7 (`references/xcode-setup.md`, section 5).
- **The app may be in use.** Don't quit, replace or relaunch a copy the student is running. Build into a separate folder.
- **Ask, don't assume.** Use your question tool if you have one (up to four questions at a time, with a recommended default). Otherwise ask in plain text, numbered, with defaults the student can accept by replying "defaults".
- **Teach the student's way.** Use the tier names, set names and token naming they choose. The student may be a designer, not a Swift engineer: explain any Swift or Xcode term the first time you use it.
- Write every decision into `systemize/PLAN.md` as you go. It is the record of the run.

Keep `tokens/`, `scripts/` and `systemize/` in the project root, next to the `.xcodeproj`. Xcode can copy everything inside the app's source folder into the app itself.

## 0 · Interview

Read `references/interview.md` and ask its rounds: structure, naming, platform. Then use its decision table to pick the architecture. Say the result back in two lines, for example:

> Architecture: base → semantic → component, one brand, light and dark.
> App: macOS 26, keep the existing `Theme` names, system colours stay in Settings and menus. Naming: plain (`color.textPrimary` → `Theme.Colors.textPrimary`).

## 1 · Scan (read only)

Follow `references/scan.md`. Write `systemize/AUDIT.md`: the project setup, any tokens that already exist, every raw colour, font, spacing, radius, stroke, opacity and duration with how often it is used, system roles, near-duplicates, and repeated UI that should become components.

Size the job from the audit:

| Size | Signs | Recommend |
|---|---|---|
| Small | ≤ 10 view files and ≤ 25 unique raw values | One go |
| Medium | 11 to 60 view files, or 26 to 80 unique raw values | Phases, about 3 sittings |
| Large | > 60 view files, > 80 unique raw values, several targets, or UIKit/AppKit screens mixed in | Phases, one per sitting |

If the signs disagree, use the larger size. Tell the student the size and your recommendation, and ask: one go, or phases?

## 2 · Plan (needs approval)

Write `systemize/PLAN.md` with:

1. The interview answers, the architecture, and any conflict with the project's own rules.
2. The token file list and `tokens.config.json` (examples in `references/architectures.md`).
3. The value map: every audited value → its base token → the semantic token(s) that will use it. Mark values that stay as they are, with the reason.
4. Names that change. If the app already has a `Theme`, the default is: none.
5. Proposed merges of near-duplicates, each on its own line, marked "approve / reject".
6. Component list: which to extract, which existing ones to rewire, and which files use each.
7. Phase plan with what gets committed at the end of each phase.

Show the student the plan summary and wait for approval. Apply only approved merges.

## 3 · Tokens

- Create `tokens/` with one DTCG JSON file per layer. Base tokens hold raw values; everything above points at the tier below with `{references}`.
- Copy `scripts/build-tokens.mjs` and `scripts/check-raw-values.mjs` into the project's `scripts/` folder. Write `tokens/tokens.config.json` for the chosen architecture.
- Run `node scripts/build-tokens.mjs`. It writes one Swift file and one asset catalog. Fix every error. Fix or explain every warning. Report every contrast FAIL to the student; never change a colour to fix contrast without approval.
- One-tier projects skip the token files and the build: tokens stay in a hand-written `Theme.swift` and colour assets (architecture A).

## 4 · Wire up

Follow `references/xcode-setup.md`:

- Swap an existing hand-written theme for the generated one without changing any names views use.
- Move what can't be generated (animations, shadows, gradients, system roles) into hand-written `extension Theme` files.
- Build, then compare the pictures. Nothing may have changed yet.

## 5 · Components

- Order: button styles and chips, then cards and rows, then bigger pieces.
- Extract repeated UI from the audit into `Components/`, one view per file, each with a `#Preview` in light and dark. Parameters are for content and variants only (`style: .reward`), never colours or sizes.
- Prefer SwiftUI's own hooks: `ButtonStyle`, `LabelStyle`, `ToggleStyle`, `ViewModifier`. Keep accessibility labels and hit areas exactly as they were.
- Two tiers: components read semantic tokens.
- Three tiers: rewire each component to component tokens (`Theme.Button.Primary.bg`). Do one component end to end, check it in every mode, then do the rest.
- Keep a `ComponentGallery` preview that shows every component in light and dark side by side. If there is one, add to it.

## 6 · Replace hardcoded values

File by file, swap every raw value for a token using the value map. Keep a checklist in `PLAN.md` and tick files off. Build after every few files.

Some numbers are not tokens: window sizes, chart heights, proportional maths (`size * 0.4`). Leave them. If the checker flags one that should stay, add `// token-ok: <reason>` to the line.

## 7 · Verify

Run all of these and paste the results into `PLAN.md`:

1. `node scripts/build-tokens.mjs --check`: generated files match the JSON, with a contrast report for every brand × mode.
2. `node scripts/check-raw-values.mjs <app folder>`: zero raw values, or each one marked with a reason.
3. The app builds with no new warnings, in every target.
4. Pictures after vs before: every screen, every mode. List any difference and whether it was an approved merge.
5. Views use no base or brand tokens. They can't: those never reach Swift. Confirm no hand-written extension adds them back.
6. Larger text (iOS) and Increase Contrast: look at the main screens and note what breaks, even if it broke before.

Building is not proof that the app still works. Say what you did not test, and give the student a short list of things to click through.

## 8 · Hand over

Write `systemize/README.md` for the student: the architecture in a text diagram, where each tier lives, how to add a colour, a size or a component, how to run the build, and what's still open. Remove the snapshot helper unless the student wants to keep it. End with a short summary: what changed, what was merged, what failed contrast, and the next step. Don't merge the branch; that is the student's call.

## Phased runs

At the end of each phase: commit, update `PLAN.md`, summarise in five lines, and ask whether to continue. When resuming, read `PLAN.md` first and carry on from the last unticked item.

## Reference files

- `references/interview.md`: the questions and the decision table.
- `references/scan.md`: what to collect, commands, the AUDIT.md template.
- `references/architectures.md`: file sets and config for each architecture, the token file format, how names turn into Swift.
- `references/xcode-setup.md`: wiring into Xcode, replacing an existing theme, what stays hand-written, brands, pictures.
- `scripts/build-tokens.mjs`: the token build and checks (Node 18+, no packages).
- `scripts/check-raw-values.mjs`: finds hardcoded values in Swift; `--audit` counts them.
- `assets/SnapshotExporter.swift`: saves macOS screens as PNG files for the before and after check.
