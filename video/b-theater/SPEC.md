# Film B: The theater

```text
GOAL:    The viewer gets the metaphor in one watch: your screen is a stage, the call is the
         audience, Backstage keeps chosen apps behind the curtain, and you share the Stage
         window. They smile at the curtain gag and remember "share the Stage".
OUTPUT:  HyperFrames, 1920 x 1080, 30 fps, EN and ES cuts via root variables (langs/).
TIME:    40 s x 30 fps = 1200 frames. Music bed ~100 BPM, 18 frames per beat.
LOOK:    ground: theater crimson #5E0E28 with vertical folds (repeating gradient, fold period
         ~180 px, fold shadow 0.30 black), deepest #2B0716 at the bottom and edges.
         stage floor: warm wood #7A4524 -> #3A1E0E, plank seams every 64 px at 0.18 black.
         proscenium: side drapes 230 px wide and a 120 px valance, same velvet, trim #C98A2E.
         ink: white #FFFFFF for titles; app windows in macOS light UI (#F5F5F7, text #1D1D1F).
         accent: gold #F0A12B -> #FFE08A, only on (a) the halo of the app that should hide,
         (b) one word per title at most, (c) the end-card line.
         titles: Inter 900, 92 px, tracking -2%, white, left-aligned at x 260 (never centred
         except the end card). Keycaps: Inter 700 64 px.
         light: one warm spotlight cone from top centre, opacity 0.16 -> 0.03; floor pool
         radial ellipse 900 x 260, 0.30. Contact shadows under actors: ellipse 0.45 black,
         blur 18 px. No grain, no vignette beyond the velvet's own darkening.
OBJECTS: front curtain (two velvet halves meeting at centre, folds, gold trim at the hem);
         stage with floor, drapes, valance, spotlight; four "actors" = app windows standing
         on the floor with contact shadows (Chatter green speech bubble, Notes yellow,
         Code dark, Browser blue), each 300 x 220 with traffic lights and its name;
         audience = five video-call tiles (dark #1C1C1E, avatar circle + initials + first
         name) in the foreground row; the Backstage menu (shared snippet, English UI); a
         macOS arrow cursor; keycaps ⌃ ⌥ ⌘ B; a window frame titled "Backstage Stage".
MOTION:  enter power3.out 0.45-0.6 s; move power2.inOut 0.6-0.9 s; exit power3.in 0.3 s;
         curtain halves open power3.inOut 1.1 s; app sent backstage: x to the wing in 0.4 s
         power3.in with 10 px horizontal blur at peak; app back on stage: 0.5 s power3.out.
         Titles: whole-line blur-in 8 px -> 0 in 0.18 s, dead still, blur-out 0.15 s.
         Springs only on the end-card icon (back.out 1.6).
SHOTS:
  1  0-4.5 s    Closed front curtain, title "Your screen is a stage" already on it at 0.2 s;
                curtain halves part 0.9-2.0 s revealing the stage and four actors under the
                spotlight. Sound: curtain swoosh at 0.9 s. Hands off: the audience row.
  2  4.5-9 s    World pushes up 120 px to bring the audience row in; tiles rise in with
                60 ms stagger; title "Every call is an audience". Hands off: one actor.
  3  9-14 s     Gold halo snaps around Chatter, audience tiles lean in (scale 1.06);
                title "Not every app should take the stage". Hands off: the menu.
  4  14-20 s    Backstage menu drops in at right; cursor travels to Chatter's checkbox and
                clicks (16.2 s), box checks, Chatter whips off into the left wing behind the
                drape (16.4 s, swoosh); title "Backstage sends it behind the curtain".
                Menu leaves at 19.2 s.
  5  20-27.5 s  Keycaps ⌃⌥⌘B land top right; press at 21.0 s: Chatter steps back on stage;
                press at 23.6 s: it whips back to the wing. Title "Need it back? One hotkey".
  6  27.5-34 s  The whole stage shrinks into a window titled "Backstage Stage" (0.9 s), the
                audience tiles fly into a column at right facing it; titles "Share the
                Stage window" then "The rest stays backstage" below the window.
  7  34-40 s    End card (shared): icon springs in, "Backstage", gold line; hold to 40 s.
BANNED:  spec.md defaults (dark void with floating UI, glow/neon/particles, purple-blue
         gradients, glass cards, cream-serif-mono look, everything centred, fade-and-slide-up
         on everything, text moving while read, corner labels/HUD, three cards in a row,
         docked logo) plus: real brand logos or names, SF Symbols, the user's real apps,
         absolute privacy promises, translated app UI.
QA:      t=0.3 (thumbnail: curtain + title), t=3.5 (stage reveal), t=11.5 (halo + lean),
         t=16.6 (Chatter leaving), t=22.0 (hotkey, Chatter back), t=31.5 (Stage window +
         audience column, longest ES line), t=38 (end card).
```
