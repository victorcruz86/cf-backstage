# Review: Film B, The theater

## Creative calls

- Built storyline B from `../STORYLINES.md` (films A and C are separate projects).
- 40 s. One world (a theater stage) that shrinks into the shared "Backstage Stage" window
  at the end, so the metaphor resolves into the real product action.
- Story beats: curtain opens on "Your screen is a stage" → the audience (call tiles) rises
  in, someone is speaking → the Chatter app gets message badges and a gold halo ("not every
  app should take the stage") → the Backstage menu checks Chatter and it whips into the
  wing → hotkey ⌃⌥⌘B brings it on and off stage → the stage becomes the Stage window, the
  audience faces it → shared end card.
- App UI (menu, window titles, app names) stays English in both cuts; titles translate.
- Gold is used only for the halo, the drape trim and the end line. Red only for the
  message badges (the leak moment).

## Measured

- `npx hyperframes check --json`: ok, 0 errors.
- Snapshots at 0.3, 3.5, 7.5, 12, 15.9, 16.6, 22, 31.5, 38, 39.75 s (EN) and the same
  beats with the Spanish strings (temporary copy with ES defaults): every Spanish title
  fits; the longest ("Backstage la manda detrás del telón") wraps to three lines at
  880 px width and clears the actors.
- Music: `bgm_001` is a 30 s catalog track, so it plays twice: 0–30 s, then from 28 s
  with media offset 16.08 s (same beat phase, 128 BPM grid) and a 1.2 s crossfade.
  The seam was placed by beat math, not heard.
- Sound effects placed so their measured peaks land one frame after the picture event.
  Nothing was listened to: levels (music 0.7, effects 0.6–0.9) are untested by ear.

## Warnings kept on purpose

- `composition_file_too_large`, `timeline_track_too_dense`,
  `nested_structure_needs_subcomposition` (10 lint warnings): the film stays in one root
  `index.html` so batch renders can swap every string variable (see `../LOOK.md`).
- `panel_out_of_canvas` (backdrop, drapes): the velvet deliberately bleeds past the frame
  while the world is pushed and scaled.
- `contrast_aa_failure` at 20 s: the Chatter window title while it is hidden behind the
  drape; it is meant to be unseen.
- `text_below_floor`: window chrome labels (24 px app names, avatar names, badges) are
  props, not reading text; the titles carry the words at 80–92 px.

## Weakest shot and next steps

- Shot 1–2: the actors are small (each window 300 × 220) relative to the frame; a slow
  push toward the stage during shot 2 would give them more weight.
- The whip into the wing is fast (0.4 s); worth checking in the render that it reads.
- With more time: a curtain-swish on the hotkey moves instead of reusing the same swish
  sample at two playback rates.
