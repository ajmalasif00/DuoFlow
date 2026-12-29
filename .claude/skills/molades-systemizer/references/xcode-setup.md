# Xcode setup

## 1 · Put the files in place

```
MyApp.xcodeproj
MyApp/                          the app's source folder
  DesignSystem/
    Theme.generated.swift       written by the build, never edited
    Tokens.xcassets             written by the build, never edited
    Theme+Motion.swift          by hand
  Components/
tokens/                         the JSON you edit
scripts/                        build-tokens.mjs, check-raw-values.mjs
systemize/                      AUDIT.md, PLAN.md, README.md
```

- **Synchronised folder:** new files join the target by themselves. Nothing to do.
- **File list (older projects):** ask the student to drag `DesignSystem` into Xcode and tick the target. Don't edit the project file by hand while Xcode is open.
- **Commit the generated files.** The app then builds on any Mac, with or without Node.
- Don't run the build as an Xcode build phase. Xcode can't always find Node, and its script sandbox blocks writing into the source folder. Run it by hand after editing the JSON; `--check` tells you if someone forgot.

## 2 · Replace an existing hand-written theme

The build refuses to overwrite files it didn't make, so the old theme is never lost by accident.

1. Write the token files with **the same names** the views use now. `Theme.Colors.board` needs the token `color.board`; `Theme.hitArea` needs a top-level `hitArea`. Use `groups` if a group name differs.
2. Run the build. Compare the colours in the new catalog with the old ones, value by value, in every appearance.
3. Move what can't be generated into `extension Theme` files (section 3).
4. In one go: delete the old `Theme.swift` and the old colour set folder (`Assets.xcassets/Theme`). Don't leave the old colours behind: two catalogs with the same colour name build without any warning, and the app may show the old value. Leave the app icon, accent colour and images where they are.
5. Build, then compare pictures. No view should have needed an edit. If one did, a name is wrong: fix the token, not the view.

If a project document says where tokens live ("put every token in Theme.swift"), propose the new wording in the plan. Change the document only if the student agrees.

## 3 · What stays hand-written

SwiftUI has things the token format can't describe. Keep them in small extensions, built from tokens:

```swift
// Theme+Motion.swift
extension Theme {
    enum Motion {
        /// State changes. A plain cross-fade when Reduce Motion is on.
        static func change(reduceMotion: Bool) -> Animation {
            reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: Theme.Durations.change)
        }
    }
}
```

Same idea for:

- **Text styles with tracking or line spacing:** a `ViewModifier` that sets font, tracking and case together.
- **Shadows and gradients:** a `ViewModifier` or a static value that uses colour and size tokens.
- **Dashed lines:** a static `StrokeStyle`.
- **System roles the student wants named:** `static let supporting = HierarchicalShapeStyle.secondary`.

Numbers inside these files are definitions, so skip the files in the check: `--ignore DesignSystem/`.

The accent colour is separate. Controls use `.tint(…)` on the window, or `AccentColor` in the main catalog. If `AccentColor` is empty, the app follows the user's own accent colour. Keep it that way unless the student decides otherwise.

## 4 · Several brands

One target per brand. Views belong to all targets; `Brands/relay/` belongs only to Relay's target. Both contain a `Theme` with the same names, so the same view compiles against either. Build every target before finishing a phase: a token missing from one brand only shows up there.

Adding a target changes signing, bundle identifiers and the store setup. Ask before doing it.

## 5 · Pictures before and after

Use mock or preview data, never the student's real data: pictures with changing content can't be compared.

### macOS

Copy `assets/SnapshotExporter.swift` into the app for the length of the run. It draws a view off screen, in light and dark, and saves PNG files:

```swift
try await SnapshotExporter.save("journey", size: CGSize(width: 980, height: 820), to: folder) {
    JourneyView().environment(mockStore)
}
```

Start it without starting the rest of the app, especially if the app has shortcuts, a menu bar item or background work. Do this in a scratch copy of the project:

1. Copy the project to a temporary folder and change the bundle identifier there, so settings and permissions stay separate.
2. Remove `@main` from the app and add a small `@main` enum that only saves pictures and then calls `exit(0)`. It needs `NSApplication.shared` running: start the saving in a `Task`, then call `app.run()`.
3. Build into the temporary folder: `xcodebuild -project … -target … -configuration Debug CODE_SIGNING_ALLOWED=NO SYMROOT=<temp>/build OBJROOT=<temp>/obj build`
4. Run the program inside the built `.app`.

Not drawn correctly off screen: glass, materials and some native controls. For those, ask the student for a screenshot, or check by eye in Xcode's preview.

### iOS

Run the app in the simulator with mock data, then for each screen:

```bash
xcrun simctl ui booted appearance dark
xcrun simctl status_bar booted override --time 9:41
xcrun simctl io booted screenshot before/home-dark.png
```

### Comparing

Take the "before" set **twice**. Screens that differ from themselves have an animation or a clock in them: compare those by eye. For all others, identical files mean an identical look:

```bash
for f in before/*.png; do cmp -s "$f" "after/$(basename "$f")" && echo "same  $f" || echo "DIFF  $f"; done
```

Open at least one picture from each set. Two blank pictures are also identical.
