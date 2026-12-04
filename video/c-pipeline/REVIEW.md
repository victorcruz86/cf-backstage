# Film C · The pipeline · REVIEW

## Creative calls

- Storyline C from `video/STORYLINES.md`: one diagram that grows from a real-looking desktop.
  A and B are built separately (`video/a-meeting`, `video/b-theater`).
- One desktop mock (`buildDesk()` in `index.html`) is reused at every scale, so the same frame
  visibly travels: hero desktop → diagram input → filtered frame → cropped frame → Stage window
  → shared window in the call → "Your screen" inset.
- The filter removes the Chatter window and the notification banner but **leaves the Chatter
  Dock icon**, which the crop then removes. That matches the code: excluding an app hides its
  windows, the Dock is a separate process and only the `sourceRect` crop removes it.
- The fail-closed beat blacks out the presentation from the moment the Dock icon starts
  bouncing (Backstage blacks out on `willLaunchApplication`, before any window) and returns
  1.6 s later without Chatter.
- App UI (Backstage Stage title, call UI, share picker, notification text) stays English in
  both cuts, per `video/LOOK.md`. Only titles and labels are variables.

## Measured

- `npx hyperframes check --json`: ok, 0 errors.
- Kept warnings:
  - `text_below_floor`: call UI text (top bar, tile names, presenting bar) drops under 28 px
    once the call window shrinks to 70.7% in shots 8-9. It is context, not reading text; the
    titles carry the line.
  - `composition_file_too_large`, `timeline_track_too_dense`,
    `nested_structure_needs_subcomposition`: the film is one root file on purpose, so batch
    renders reach every string variable (`video/LOOK.md`, Languages).
  - `duplicate_audio_track` on overlapping tick tails at 14.8/15.3/15.8 s (gone after
    trimming ticks to 0.4 s; may reappear as info).
- `data-hold` on `#c-src` and `#c-out`: the banner arrival and the Dock/menu-bar crop happen
  inside desktop mocks marked `data-layout-ignore`, so the dead-stretch detector cannot see them.
- Music: `assets/audio/music.wav` (HeyGen catalog, 81 s, true peak 0 dBTP with 2 clipped
  samples near 48 s of the file) entered at 20 s, volume 0.55, so the mix peaks around -5 dB.
  Sound was measured, not heard.

## Looked at

- QA frames at 1.5, 3, 7.5, 13.5, 18.5, 23.5, 28, 31.4, 34, 38.8, 44.5, 50.5 s (EN) and the
  same shots with Spanish strings (temporary copy with `langs/es.json` values): every Spanish
  title fits in two lines inside the 1536 px title box.
- Review sheets (beats, seams, phone).

## Weakest shot and what I would change

- Shots 3-5 at phone width: the diagram labels (`ScreenCaptureKit`, `SCContentFilter`, the
  exclusion list) are 28-32 px on a 1920 frame and hard to read at 360 px. With more time:
  push the camera in on the gate during shot 4 so the list reads at ~2x.
- The end card enters on a hard cut from the hotkey shot to an empty curtain for 0.1 s before
  the icon drops.

## Not checked

- The rendered MP4 (the parent renders all six files). After rendering, run
  `npx hyperframes audio <video> --json` to confirm the hits land and loudness is in range.
