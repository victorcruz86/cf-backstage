# Backstage

macOS menu bar app that hides selected apps from screen sharing. It captures the
screen with ScreenCaptureKit, excludes the apps you pick, crops out the Dock and
menu bar, and renders the result in a "Stage" window. You share that window in
the video call instead of your whole screen.

## Language policy (mandatory)

**Everything in this repository is written in English**, with the one exception below:

- Source code, identifiers, file and folder names
- Code comments and doc comments
- Documentation (README, docs, this file)
- UI strings, log messages and error messages
- Commit messages, branch names, PR titles and descriptions
- Issue text, TODOs and changelogs

**One exception:** the documentation site (`docs/`) and the explainer videos (`video/`)
are bilingual. English is the source; Spanish is provided alongside it (Spanish strings,
`langs/es.json`, Spanish video cuts). Everything else, including the app UI shown in the
videos, stays English.

Chat replies to the user may follow the user's language. Anything written into
the repo or into git history must be in English.

## Stack

- Swift 6 toolchain, SwiftPM executable target (no Xcode project)
- SwiftUI `MenuBarExtra` + AppKit where needed
- ScreenCaptureKit for capture, Carbon `RegisterEventHotKey` for the global hotkey
  (needs no Accessibility permission)
- Minimum macOS 15

## Build and run

```bash
./scripts/build-app.sh          # builds release and assembles build/Backstage.app
open build/Backstage.app        # always launch the bundle, never `swift run`
```

Screen Recording permission is tied to the bundle ID and code signature. The
build script signs with a real code-signing identity when one exists; ad-hoc
signing makes macOS ask for permission again after every rebuild.

## Privacy rules (fail closed)

These are correctness requirements, not polish:

- Always exclude Backstage's own bundle from capture (avoids a mirror loop).
- Never set `sharingType = .none` on the Stage window: the call app must capture it.
- Persist hidden apps by bundle ID so apps that are not running can be on the list.
- Rebuild the capture filter whenever an app launches or quits.
- Every launch starts in the hidden state, never revealed.
- If the filter cannot be built or the stream fails, show a placeholder, never an
  unfiltered frame.
