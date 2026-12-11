# Speech Coach: Phase 1 Build Brief

## Who I am and how to work with me
I'm a UI/UX designer, not a Swift engineer. This is a personal experiment that runs only on my own Mac.
- Build in small steps. After each step, make sure it compiles, then tell me in plain language what changed and how to test it.
- Before adding any third-party package, ask me first and explain why it's needed.
- Keep the code simple and readable. This is a prototype, not production code.
- If an Apple API behaves differently from what this brief assumes, stop and tell me. Don't work around it silently.

## The goal of Phase 1
Prove the pipeline: **hold a key → speak → Apple transcribes on-device → save the RAW transcript → paste it where my cursor is.**

The main question Phase 1 answers: *does Apple's on-device transcriber keep my grammar mistakes word for word?* So the raw transcript is the most important data in this app. It must never be corrected, cleaned or lost.

## Not in Phase 1 (don't build these)
Grammar polishing, AI calls, cloud, accounts, dashboards, scorecards, audio recording or storage, iPhone version.

## Platform
- My Mac: Apple Silicon (M1), macOS 27. Xcode project already created: macOS App, SwiftUI, named `SpeechCoach`.
- Deployment target: macOS 26.0 (needed for SpeechAnalyzer).
- Swift + SwiftUI. Use Apple frameworks wherever possible.

## What to build

### 1. A menu bar app
- Runs in the menu bar only, with no Dock icon (`LSUIElement` / `MenuBarExtra`).
- The menu bar icon shows the state: idle, listening, transcribing. Use SF Symbols.
- The menu shows the last transcript (first ~60 characters), plus "Open History", "Export Today", "Open Data Folder", "Settings", "Quit".

### 2. Push-to-talk hotkey
- **Hold Right Option** to talk, release to finish. Default to this, with a fallback setting for a regular shortcut (e.g. ⌥Space) in case holding a single modifier is unreliable.
- When the key is pressed, record the frontmost app (name + bundle ID). This is the "source app" for the dictation.

### 3. On-device transcription
- Capture the mic with `AVAudioEngine` and stream it into **SpeechAnalyzer + SpeechTranscriber**, converting audio to the analyzer's best available format.
- Use `AssetInventory` to make sure the speech model for the locale is installed, and download it if needed.
- Locale: check whether **English (India) `en-IN`** is supported. Use it if so, otherwise `en-US`. Make the locale a setting so I can compare both.
- Ask for **word-level timings and confidence** in the results.
- Show live (volatile) text in a small floating pill near the top of the screen while I speak. Keep it minimal.
- When the key is released, finalize and take the final text.

### 4. Save the RAW transcript first, before anything else
Store data locally in SQLite (GRDB is fine if you ask me first; SwiftData is also acceptable). Location: `~/SpeechCoach/speechcoach.sqlite`.

Table `dictations`:
| field | notes |
|---|---|
| id | UUID |
| created_at | timestamp |
| duration_ms | how long I held the key |
| source_app_name, source_app_bundle_id | from the frontmost app at key press |
| locale | e.g. en-IN |
| raw_text | exactly what the transcriber returned, untouched |
| words_json | array of `{word, start_ms, end_ms, confidence}` |
| pasted_text | what was actually pasted (same as raw in Phase 1) |

Save happens **before** pasting, so a paste failure never loses data.

### 5. Paste into the active app
- Save my current clipboard → put the transcript on the clipboard → simulate ⌘V with `CGEvent` → restore my old clipboard after a short delay.
- Needs Accessibility permission (see below).

### 6. Privacy rules
- Never record or store audio. Text only.
- An **excluded apps** list in Settings (start with 1Password, Keychain Access, banking apps). In those apps: still paste, but **don't save** the transcript.
- A "Pause saving" toggle in the menu.

### 7. History window
A simple list of recent dictations: time, source app, raw text. Clicking one shows its words with confidence (highlight words under 0.5 confidence). This is my verbatim-test tool.

### 8. Export for the engine (connects to Phase 2)
"Export Today" writes `~/SpeechCoach/inbox/YYYY-MM-DD.json`: an array of today's dictations with all the fields above.

## Permissions and onboarding
The app needs **Microphone**, **Speech Recognition** and **Accessibility**. On first launch, show a simple setup window that explains each permission in one sentence *before* the system prompt appears, with a button to grant it and a checkmark once granted. For Accessibility, open the right System Settings pane.

Note: rebuilding the app can reset Accessibility permission during development. Tell me if I need to re-grant it, and use a stable signing identity (my personal team) to reduce this.

## Definition of done
1. I hold Right Option in Notes, say "She don't like the new design", release, and exactly that text is pasted.
2. The same text appears in History with source app = Notes, plus word timings and confidence.
3. I read these test sentences and the raw text keeps every mistake:
   - "She don't like the new design. Yesterday I go to the office and meet the client."
   - "I bought new laptop for the work. We discussed about the pricing."
   - "Please revert back back by today evening. Kindly do the needful. I have three meeting today."
   - "I will send the file on Monday, no, Tuesday."
4. Dictating in an excluded app pastes but saves nothing.
5. Export Today creates a valid JSON file in `~/SpeechCoach/inbox/`.
6. No audio file exists anywhere on disk.

## Build order (suggested)
1. Menu bar shell + permission setup window
2. Mic capture + SpeechTranscriber, printing text to the console
3. Hotkey push-to-talk + floating live pill
4. SQLite save + History window
5. Paste via clipboard + ⌘V
6. Excluded apps, pause toggle, Export Today
