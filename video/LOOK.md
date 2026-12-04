# Shared look for the Backstage films

All three films (A meeting, B theater, C pipeline) share this kit so they read as one
family. Each film keeps its own world (desktop, theater, diagram) on top of it.

## Output

- HyperFrames, 1920×1080, 30 fps, MP4 (H.264), `--crf 26` or similar so each file stays
  under ~10 MB.
- One HyperFrames project per film: `video/a-meeting/`, `video/b-theater/`, `video/c-pipeline/`.
- Renders: `docs/assets/videos/<film>-en.mp4` and `docs/assets/videos/<film>-es.mp4`,
  plus a poster frame `docs/assets/videos/<film>-<lang>.jpg` (a representative frame,
  never black).
- Length: A 45-60 s, B 35-50 s, C 40-55 s.

## Languages

- Every on-screen string is a root variable declared on `index.html`'s `<html>` with the
  English text as default, bound with `data-var-text`. Keep the whole film in the root
  `index.html` (no sub-compositions), so batch renders reach every string.
- `langs/en.json` and `langs/es.json` hold the values; `langs/batch.json` is a JSON array
  of the two objects. Render both with `npx hyperframes render --batch langs/batch.json`
  (or two renders with `--variables-file`).
- Spanish lines run ~20% longer: lay out for the Spanish length.
- Spanish copy is natural, neutral Spanish (not a literal translation). Keep "Backstage",
  "Stage" and the hotkey as is.

## Copy rules

- The recreated app UI (Backstage menu, window titles, macOS labels) stays in **English**
  in both cuts, because the real app is English. Only titles translate.
- No absolute promises ("nobody can ever see it", "100% private"). The README lists real
  leaks (⌘⇥, Mission Control, an auto-hide Dock). Say what Backstage does, not more.

## Shared snippets

`video/shared/snippets.html` holds the masks glyph, the Backstage menu mock and the end
card (markup, CSS and the `bsEndCard()` helper). Paste them; do not redraw them. Copy
`video/shared/app-icon.png` into the film's `assets/`.

## Palette

| Role | Hex | Use |
| --- | --- | --- |
| Curtain deep | `#2B0716` | darkest crimson, theater ground, vignettes |
| Curtain | `#5E0E28` | main brand ground |
| Curtain light | `#A3203F` | highlights on curtain folds |
| Gold (accent) | `#F0A12B` → `#FFE08A` | one accent per shot: the key word, the payoff, the hidden app's halo |
| Silver | `#F4F6FB` → `#AEB7CC` | secondary mask, neutral UI highlights |
| macOS light UI | `#F5F5F7` window, `#FFFFFF` panels, `#1D1D1F` text, `#6E6E73` secondary | desktop and app windows |
| Danger | `#FF3B30` | only the "You are presenting" / leak moment |

No purple or blue gradients, no neon, no glow, no glass cards.

## Type

- Inter (bundled): titles Inter 900, 84-110 px, tracking -2%; secondary Inter 700, 40-52 px;
  UI text Inter 400/700 at real macOS sizes scaled for 1080 (13 pt menu text ≈ 26 px).
- JetBrains Mono 700 only for code-like labels in film C.
- Titles: at most ~10 words on screen, one line at a time, held 0.5 s + 0.3 s per word.

## Objects

- **Menu bar icon:** theater masks glyph, drawn as SVG (do not use SF Symbols).
- **App icon:** `Resources/AppIcon.icns`; a PNG copy for films lives at
  `video/shared/app-icon.png` (1024 px).
- **Backstage menu:** rebuild it in HTML from the real app: header "Backstage" with status
  line, "Open Stage" button, "Reveal selected apps" switch with "Hotkey: ⌃⌥⌘B", radio
  "Hide selected apps / Show only selected apps", checkboxes "Crop out Dock and menu bar",
  "Hide notification banners", list "Apps to hide" with checkboxes, "Add…", footer
  "Share the “Backstage Stage” window in your call." and "Quit".
- **Stage window:** a macOS window titled "Backstage Stage" showing the filtered desktop.
- **Generic apps only:** invent neutral apps (e.g. "Chatter" chat app with a speech-bubble
  icon, "Tunes" music app, "Notes", "Code", "Browser"). No real brand logos or names.
- **Video call:** a generic call UI (tiles with initials, a red "You are presenting" bar).
  Never imitate Zoom, Meet or Teams.

## Motion

- Enter: `power3.out`, 12-18 frames. Move: `power2.inOut`, 18-30 frames. Exit: `power2.in`,
  9-12 frames. Springs only on mask/icon pops (damping ~0.55).
- One hero move per shot; nothing drifts after it lands.
- Hiding an app: the window and its Dock icon fold away with a quick swish (scale to 0.9 +
  opacity to 0 in 9 frames), never a slow fade.

## Sound

- Music from the HeyGen catalog via `npx hyperframes media-use resolve --type bgm`, matched
  to each film's line in `STORYLINES.md`. Enter at a strong bar, fade under the end card.
- Effects only on visible causes: click on cursor clicks, a swish when an app leaves the
  stage, a pop when the masks land on the end card.

## End card (all films)

- Curtain ground (`#5E0E28` with soft vertical folds), app icon 280 px centred above
  "Backstage" (Inter 900, 120 px, white), one line below in Inter 700 48 px gold:
  EN "Share the Stage, not your screen." / ES "Comparte el Stage, no tu pantalla."
- Icon carried in with a spring, name and line land after it, hold 2.5 s.

## Banned

Everything in the HyperFrames spec's "BANNED by default" list, plus: real brand logos or
names, SF Symbols, the user's real app list or personal data.
