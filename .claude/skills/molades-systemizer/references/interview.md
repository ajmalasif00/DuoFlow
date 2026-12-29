# Interview

Three rounds. Ask each round as one set (up to four questions), give a recommended default for each, and accept "defaults". Look at the project first: skip a question the code already answers, and say so.

## Round 1 · Structure

1. **How many brands will this app carry?**
   - One (default)
   - Two or more, each shipped as its own app
   - Two or more, switched while the app is running (see the note under the table)
2. **Which appearances now?**
   - Light and dark (default: macOS and iOS users expect both)
   - One only
   - Light, dark and increased contrast
3. **How many tiers do you want?**
   - One: a hand-written `Theme.swift` and colour assets, no build step
   - Two: base → semantic
   - Three: base → semantic → component (default)
   - Recommend for me
4. **What should happen to Apple's own colours and text styles** (`.secondary`, `.font(.caption)`, materials)?
   - Keep them where they are used now (default, the only choice that is certain to look the same)
   - Keep them in native surfaces such as Settings and menus, move the rest to your tokens (a visible change, approved screen by screen)

## Round 2 · Naming

Skip this round if the app already has a theme with sensible names. Keep those names, and say so.

1. **What do you call your token sets?**
   - base · semantic · component (default)
   - primitive · semantic · component
   - core · alias · component
   - My own: tell me
2. **How should token names read?**
   - Plain: `color.bg.default` → `Theme.Colors.Bg.default` (default)
   - Flat: `color.textPrimary` → `Theme.Colors.textPrimary`
   - My own: give me two examples
3. **What is the theme called in code?** Default `Theme`. A product name works too (`Relay.Colors.Bg.default`).
4. **Colour format in base tokens?**
   - HSL with hex (default: easy to reason about, and the hex keeps the exact value)
   - Hex only
   - OKLCH (even steps; only for new ramps, since converting can shift a colour slightly)

Set names are for files and conversation. In the config, `tier` is always base, brand, semantic or component.

## Round 3 · Platform and pace

Ask after the scan, so you can say what the project already uses.

1. **Text size (iOS only).** Fixed sizes ignore the user's text size setting.
   - Keep sizes exactly as they are (default)
   - Let text scale: same size at the standard setting, larger when the user asks for it (needs a layout check)
2. **One go or phases?** Give your recommendation from the audit size.
3. **How strict is "same look"?**
   - Exactly the same: keep every value, even near-duplicates (default)
   - Snap to scales: merge near-duplicates I approve one by one

## Decision table

| Brands | Appearances | Architecture |
|---|---|---|
| 1 | any | base → semantic (→ component); appearances are semantic modes |
| 2+, separate apps | any | base → **brand** → semantic (→ component); one Swift file and one catalog per brand |
| 2+, switched live | any | not built by this skill yet, see below |

- "One tier" overrides the table: hand-written `Theme.swift`, colour assets, no build.
- "Recommend for me": two tiers for a single app built by one person or a small team; three tiers when components are shared between apps, or when a component needs its own rule.
- **Live brand switching.** The generated `Theme` is a set of fixed names, so it can't change brand while the app runs. That needs a theme object passed through SwiftUI's environment, and every view has to read it from there. Say this plainly, ask whether separate apps would do, and if not, plan it as its own project.
