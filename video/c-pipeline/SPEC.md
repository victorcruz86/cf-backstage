# Film C · The pipeline · SPEC

GOAL:    A developer or curious viewer understands how Backstage works end to end: one frame of
         the real screen loses the picked app, the banner and the Dock, lands in the Stage
         window, and that window is what the call shares.
OUTPUT:  HyperFrames, 1920 x 1080, 30 fps, MP4. EN and ES cuts via `langs/batch.json`.
TIME:    52 s x 30 = 1560 frames. Music 80 bpm (0.75 s / beat), track entered at 20 s.
LOOK:    Ground: curtain crimson `#5E0E28` → `#2B0716` vertical gradient with soft folds
         (repeating 0 → 0.22 black every 274 px), fixed, never moves.
         Diagram parts: light macOS UI (`#F5F5F7` windows, `#1D1D1F` text), drop shadow
         0 24 60 rgba(0,0,0,0.35). Arrows and labels white; gold `#F0A12B` once per shot
         (the leak rings, the "Chatter" exclusion line, the crop rect, the chosen window,
         the revealed window). Danger red `#FF3B30` only for the "You are presenting" bar.
         Titles Inter 900 60 px / 1.1, tracking -1%, white, left-aligned at x 192, top 110,
         max width 1536 (2 lines allowed for Spanish). Technical labels JetBrains Mono 700
         28 px white. Part labels Inter 700 32 px white.
         Desktop wallpaper: warm sand gradient `#F1E3CF` → `#D9B48F` → `#B88A63` (no blue).
OBJECTS: A macOS-like desktop (menu bar, Dock, three windows: Notes, Browser, Chatter, plus a
         Chatter notification banner) drawn at 1300 x 812 and reused at every scale.
         The filter as a vertical gate (dark crimson slab, gold edge, `SCContentFilter`).
         The Backstage Stage window (macOS window, title "Backstage Stage").
         A generic call window (light, red presenting bar, two initials tiles, share picker).
         Keycaps ⌃ ⌥ ⌘ B. Masks glyph and end card from `video/shared/snippets.html`.
         App UI text stays English in both cuts.
MOTION:  Enter power3.out 12-18 f; move power2.inOut 18-30 f; exit power2.in 9-12 f.
         Swish-out: scale 0.9 + opacity 0 in 9 f. Camera: one pan (world x 0 → -960) at 25.2 s,
         36 f power2.inOut. Springs only on keycaps and end-card icon.
SHOTS:
  S1 0.0-5.0    Hero desktop (scale 0.9). Title t1 at 0.4. Banner slides in at 2.0 (tick).
  S2 5.0-10.0   Title t2. Gold ring on Chatter window 5.3 + label; ring on Dock icon 6.5 + label.
  S3 10.0-14.5  Rings out. Desktop shrinks to the diagram's left (10.2-11.2). Title t3.
                "ScreenCaptureKit" label 11.3, arrow 11.8, filter gate rises 12.4 (tick).
  S4 14.5-20.0  Title t4. Exclusion lines tick in (14.8/15.3/15.8). Arrow 16.3. Filtered frame
                slides out of the gate 16.6; Chatter + banner swish away at 17.2 (swish).
  S5 20.0-25.0  Title t5. Gold dashed crop rect 20.4, label `sourceRect` 20.8. Menu bar and Dock
                slide off 22.0.
  S6 25.0-29.0  Title t6. Camera pans 25.2. Arrow 26.4. Stage window builds 26.7.
  S7 29.0-36.0  Title t7. Call window rises over everything 29.2. Share picker: cursor picks
                "Window · Backstage Stage" (click 31.3), then "Share" (click 32.2). Picker closes,
                presentation shows the Stage image with the red bar.
  S8 36.0-42.0  Title t8. Call moves right, "Your screen" inset enters left. Chatter launches in
                the inset 38.0; presentation is black 38.6-39.6 (fail closed), then returns
                without Chatter.
  S9 42.0-47.5  Title t9. Keycaps 42.3. Press 43.3 → Chatter appears in the presentation (gold
                ring). Press 45.3 → gone (swish).
  S10 47.5-52.0 End card (shared), music fades.
BANNED:  The spec defaults (dark void, glow, purple/blue gradients, glass cards, cream-serif,
         everything centred, fade-and-slide-up everywhere, text moving while read, corner
         labels, three cards in a row, docked logo), plus real brand names/logos, SF Symbols,
         numbered step labels, absolute privacy promises.
QA:      t=1.5 hero desktop reads as a desktop; t=7.5 both rings + labels; t=13.5 diagram with
         gate; t=18.5 filtered frame without Chatter/banner; t=23.5 cropped frame;
         t=28.0 Stage window; t=34.0 call presenting; t=39.0 black presentation; t=44.5 revealed
         Chatter; t=50.5 end card. Spanish: t2/t8/t9 fit within 2 lines.
