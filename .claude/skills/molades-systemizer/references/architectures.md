# Architectures

Four shapes. Pick one from the interview's decision table, then copy its file set and config.
Semantic tokens point at base (or brand), component tokens point at semantic. Raw values live in base only.

## How tokens reach SwiftUI (read once)

- **Colours** go into an asset catalog: one named colour with a value per appearance. The system picks the right one, so views never check for dark mode.
- **Everything else** becomes a fixed Swift value: `Theme.Space.m`, `Theme.Fonts.title`.
- **Base and brand tokens never reach Swift.** The build uses them to work out values and then leaves them out. A view can't use a raw ramp step, because there is no name for it.
- **Component tokens stay linked:** `Theme.Card.padding` is written as `Theme.Space.l`, not as a copied number.
- Only colours can differ between appearances. The build stops if a size does.

---

## A · One tier (hand-written)

For: a single app, one person, no plans to share components. No build step, no Node.

`Theme.swift` holds names and values; colours live in `Assets.xcassets/Theme` with Any and Dark appearances:

```swift
enum Theme {
    enum Colors { static let card = Color("Theme/card") }
    enum Space { static let m: CGFloat = 16 }
}
```

Limits to tell the student: no ramps, so the same hex can sit under several names; no contrast check; no record of why a value exists. Moving to B later changes no view, because the names stay.

## B · Two tiers: base → semantic

```
tokens/
  base.tokens.json            raw ramps, sizes, fonts
  semantic.tokens.json        roles that don't change by appearance (space, radius, font)
  semantic.light.tokens.json  colour roles, light
  semantic.dark.tokens.json   colour roles, dark (same names)
  tokens.config.json
```

```json
{
  "theme": "Theme",
  "swift": "MyApp/DesignSystem/Theme.generated.swift",
  "catalog": "MyApp/DesignSystem/Tokens.xcassets",
  "layers": [
    { "file": "base.tokens.json", "tier": "base" },
    { "file": "semantic.tokens.json", "tier": "semantic" },
    { "file": "semantic.light.tokens.json", "tier": "semantic", "group": "mode", "option": "light" },
    { "file": "semantic.dark.tokens.json", "tier": "semantic", "group": "mode", "option": "dark" }
  ],
  "contrast": [
    ["color.fg.default", "color.bg.default", 4.5],
    ["color.fg.muted", "color.bg.default", 4.5]
  ]
}
```

Paths start at the folder that holds `tokens/`. Put every text and background pair the app really uses in `contrast`: 4.5 for text, 3 for large text (24 pt, or 18.5 pt bold) and for shapes that carry meaning.

**Increased contrast:** add layers with the options `light-high-contrast` and `dark-high-contrast`. Every mode needs every name.

## C · Three tiers: base → semantic → component

Same as B plus one file:

```json
{ "file": "component.tokens.json", "tier": "component" }
```

```json
{
  "button": { "primary": {
    "bg": { "$type": "color", "$value": "{color.bg.accent}" },
    "paddingX": { "$type": "dimension", "$value": "{space.l}" }
  } }
}
```

→ `Theme.Button.Primary.bg`. Add contrast pairs for component tokens that carry text.

## D · Several brands, each its own app

Add one brand layer per brand and `{brand}` in both paths:

```json
{
  "swift": "Brands/{brand}/Theme.generated.swift",
  "catalog": "Brands/{brand}/Tokens.xcassets",
  "layers": [
    { "file": "base.tokens.json", "tier": "base" },
    { "file": "brand.relay.tokens.json", "tier": "brand", "group": "brand", "option": "relay" },
    { "file": "brand.kite.tokens.json", "tier": "brand", "group": "brand", "option": "kite" },
    { "file": "semantic.tokens.json", "tier": "semantic" },
    { "file": "semantic.light.tokens.json", "tier": "semantic", "group": "mode", "option": "light" },
    { "file": "semantic.dark.tokens.json", "tier": "semantic", "group": "mode", "option": "dark" }
  ]
}
```

Brand files use the same token names, so semantic tokens can point at `{brand.accent.6}` without knowing which brand it is. Each brand's folder belongs to that brand's target only; the shared views compile into every target. See `xcode-setup.md`, section 4.

---

## Token file format (DTCG)

```json
{
  "base": {
    "color": { "$type": "color",
      "green": { "8": { "$value": { "colorSpace": "hsl", "components": [148, 25, 25], "hex": "#2f4f3e" } } } },
    "size": { "$type": "dimension", "16": { "$value": { "value": 16, "unit": "px" } } },
    "font": {
      "family": { "$type": "fontFamily", "sans": { "$value": "system-ui" }, "serif": { "$value": "ui-serif" } },
      "size": { "$type": "dimension", "17": { "$value": { "value": 17, "unit": "px" } } },
      "weight": { "$type": "fontWeight", "semibold": { "$value": 600 } }
    },
    "time": { "$type": "duration", "quick": { "$value": { "value": 350, "unit": "ms" } } }
  }
}
```

```json
{
  "space": { "$type": "dimension", "m": { "$value": "{base.size.16}" } },
  "font": { "$type": "typography",
    "title": { "$value": {
      "fontFamily": "{base.font.family.sans}",
      "fontSize": "{base.font.size.17}",
      "fontWeight": "{base.font.weight.semibold}" } } }
}
```

- Put base tokens under a `base` group so names never collide with semantic ones.
- `px` in the file is a point in SwiftUI. The token format has no "pt".
- **Hex wins.** If a colour has a `hex`, that exact value is used and the components are checked against it. Always include it for colours that came from the app.
- `$description` becomes a doc comment, which shows in Xcode's autocomplete.
- A raw value above base needs a reason: `"$extensions": { "org.molades": { "exception": "one-off illustration colour" } }`.

### Fonts

| Family in JSON | SwiftUI |
|---|---|
| `system-ui` | SF Pro |
| `ui-serif` | New York (`design: .serif`) |
| `ui-rounded` | SF Rounded (`design: .rounded`) |
| `ui-monospace` | SF Mono (`design: .monospaced`) |
| anything else | `Font.custom("Name", …)`: use the PostScript name |

Extras go in `"$extensions": { "org.molades.swift": { … } }`:

- `"monospacedDigit": true`, `"italic": true`
- `"textStyle": "caption"`: Apple's own text style, which scales with the user's text size. Leave out `fontSize`.
- `"relativeTo": "body"`: a custom font that scales with the user's text size.

A fixed-size system font can't scale. SwiftUI has no `relativeTo` for system fonts, so letting system text scale means picking the nearest `textStyle`, or `@ScaledMetric` in the view. Either may change the look: show it first.

A `Font` can't hold line height or letter spacing. Make them dimension tokens (`tracking.sectionLabel`) and apply both in one `ViewModifier`.

### What each type becomes

| Token type | Swift |
|---|---|
| color | `Color`, from the catalog |
| dimension | `CGFloat` |
| typography | `Font` |
| number | `Double` (opacity) |
| duration | `Double`, in seconds |
| fontWeight | `Font.Weight` |
| shadow, gradient, border, strokeStyle, transition | not generated: write it by hand (`xcode-setup.md`, section 3) |

### Names

| JSON | Swift |
|---|---|
| `color.bg.default` | `Theme.Colors.Bg.default` |
| `color.textPrimary` | `Theme.Colors.textPrimary` |
| `space.gap-sm` | `Theme.Space.gapSm` |
| `size.16` | `Theme.Size._16` |
| `hitArea` (no group) | `Theme.hitArea` |

`color`, `font` and `duration` become `Colors`, `Fonts` and `Durations`, because `Theme.Color` would hide SwiftUI's own `Color`. Change any group's name with `"groups": { "space": "Spacing" }`.

## Sharing components between apps

Put the generated files and the components in a Swift package. In the config set `"bundle": ".module"`, so colours are found inside the package, and `"public": true`. Add the catalog under `resources: [.process("Tokens.xcassets")]` in `Package.swift`. Only worth it when a second app really uses the components.
