# Film A: The meeting moment

GOAL:    a stranger understands in one viewing: pick apps in Backstage, share the
         "Backstage Stage" window, and those apps stay out of the call.
OUTPUT:  HyperFrames, 1920x1080, 30 fps; EN and ES cuts via `langs/batch.json`.
TIME:    46.4 s x 30 = 1392 frames.
LOOK:    ground: curtain crimson `#5E0E28` with soft vertical folds (frame around the screen);
         the "screen" is a 1600x900 macOS desktop (scale 0.8333 of 1920x1080) at x160 y20,
         radius 24 px, shadow 0 30 80 rgba(0,0,0,.45). Titles live in the band below it.
         Wallpaper: warm sand `#F6E7DC` -> `#E8C3B0` -> `#C98E80`, no blue or purple.
         UI: macOS light (`#F5F5F7`, `#FFFFFF`, ink `#1D1D1F`, secondary `#6E6E73`).
         Accent: gold `#F0A12B`, only on the revealed app's halo, the keycaps and the end line.
         Danger red `#FF3B30` only for the presenting banner and the leak rings.
         Titles: Inter 900, 64 px, white, left-aligned at x160 y944, one line, max ~48 chars.
         Panel labels: Inter 800, 52 px (cam space), `#1D1D1F` on the curtain? no: white.
OBJECTS: a macOS desktop (menu bar with the masks glyph, Code window, Browser window,
         "Chatter" personal chat window, Dock with running dots); the real Backstage menu
         (shared snippet, English UI); a generic call window ("Design review", three tiles,
         controls, presenting banner); the "Backstage Stage" window inside the call;
         keycaps ⌃ ⌥ ⌘ B; the end card (shared snippet).
MOTION:  enter power3.out 12-18 f; move power2.inOut 18-30 f; exit power2.in 9-12 f;
         app removal: scale 0.9 + opacity 0 in 9 f ("swish"); keycaps press: y +8 px, 4 f.
         Titles wipe in left->right with clip-path (12 f) and wipe out (8 f); never slide up.
SHOTS:
  S1 0.0-4.2    desktop; red "You are presenting" banner drops in (0.5). T1 "You're sharing your screen".
  S2 4.2-9.0    red rings pulse once on the Chatter window and its Dock icon. T2 the leak.
  S3 9.0-14.8   camera pushes to the top-right (x1.3); cursor clicks the masks glyph, the
                Backstage menu drops, cursor ticks "Chatter". T3 product reveal, T4 tick apps.
  S4 14.8-22.0  pull back to a split: "What you see" (desk) | "What they see" (call). In the
                call copy the Chatter window, Dock and menu bar swish away. T5.
  S5 22.0-28.0  split collapses into the call; the stage window is titled "Backstage Stage". T6.
  S6 28.0-36.4  keycaps ⌃⌥⌘B press: Chatter returns to the stage with a gold halo; press again,
                it swishes away. T7, T8.
  S7 36.4-41.4  show-only mode: wallpaper and Code leave the stage, only Browser remains on dark. T9.
  END 41.4-46.4 shared end card, line "Share the Stage, not your screen."
SOUND:   light, curious music bed 100-115 bpm; click on 10.3 and 13.1; swish on 17.0 and
         33.2; key ticks on 28.6 and 32.9; pop on the end-card icon 41.5.
BANNED:  spec defaults; real brand names or logos; SF Symbols; text sliding up; pills;
         blue/purple gradients; the user's real apps.
QA:      2.5 (banner + T1), 6.5 (rings), 13.2 (menu, Chatter ticked), 19 (split, Chatter gone
         on the right), 25 (call with "Backstage Stage"), 29.5 (keycaps + gold halo),
         39 (show-only dark stage), 45 (end card); ES cut at 19 and 25 (longest lines).
