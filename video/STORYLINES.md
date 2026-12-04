# Backstage explainer: storylines

One idea to remember: **share the Stage window, not your screen, and the apps you pick stay backstage.**

Assumptions for every storyline: 45 to 60 s, 1920×1080 at 30 fps, one cut in English and one in Spanish, music and UI sound effects, large on-screen titles carry the words (no voiceover unless chosen).

## A. The meeting moment (recommended)

A strangers-first story: everyone has felt the "wait, they can see my Dock" panic.

- **Device and form:** a moment in someone's day, life before and after, in one continuous take across a macOS desktop and a video call.
- **What the viewer sees and feels:** someone shares their screen in a call; a personal app is open and its icon sits in the Dock in plain view. Backstage is switched on, the app and the Dock vanish from what participants see while the person keeps working normally.
- **First two seconds:** a red "You are presenting" banner slides over a busy desktop, the cursor freezes over a chat app icon in the Dock.
- **Beats:** sharing banner → the leak (Dock icon, open window) → masks icon in the menu bar → tick the app → split view "You see / They see" collapses into "They see" → hotkey ⌃⌥⌘B brings the app on stage and back → "Share the Stage, not your screen" → icon end card.
- **Look:** a real-looking macOS desktop; the icon's crimson curtain and gold mask as the only accent.
- **Sound:** light, curious music; soft clicks, a swish when an app leaves the stage.

## B. The theater

The bold one: the product's own metaphor, staged literally.

- **Device and form:** the object is the explanation; a flight through one world (a theater).
- **What the viewer sees and feels:** your screen is a stage, every app is an actor, the call participants are the audience. Backstage pulls the chosen actors behind the curtain; the audience only ever sees the stage.
- **First two seconds:** a curtain opens on a stage where app windows stand like actors under a spotlight; an audience of video tiles faces them.
- **Beats:** the stage and audience → an actor who should not be there → the masks pull it behind the curtain → hotkey drops the curtain and raises it again → the audience watches only the stage → end card.
- **Look:** crimson velvet, warm spotlight, gold masks, app windows as flat actors.
- **Sound:** theatrical, playful strings; a curtain swoosh on each hide and reveal.

## C. The pipeline

For developers and the README: how it works, built one part at a time.

- **Device and form:** one diagram that grows, continuous transformation.
- **What the viewer sees and feels:** one real frame of the screen travels through ScreenCaptureKit, loses the hidden apps and the Dock, lands in the Stage window and goes out to the call.
- **First two seconds:** a full desktop frame with three app windows; one window is outlined in red.
- **Beats:** the frame → filter removes the outlined app → crop removes Dock and menu bar → the Stage window → the call app picks that window → fail-closed blackout when a hidden app launches → end card.
- **Look:** clean light diagram on the curtain crimson, monospace labels on each part.
- **Sound:** minimal electronic pulse, ticks as each part appears.
