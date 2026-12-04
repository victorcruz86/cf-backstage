# Backstage

Hide selected apps from screen sharing on macOS.

Backstage lives in the menu bar. It captures your screen with ScreenCaptureKit,
removes the apps you pick, crops out the Dock and the menu bar, and shows the
result in a window called **Backstage Stage**. In Zoom, Meet or Teams you share
that window instead of your whole screen. Participants see your desktop live,
without the hidden apps.

## Documentation and videos

**Online:** <https://victorcruz86.github.io/cf-backstage/> (English and Spanish:
[EN](https://victorcruz86.github.io/cf-backstage/?lang=en) ·
[ES](https://victorcruz86.github.io/cf-backstage/?lang=es)).

The site is built by GitHub Pages from [`docs/index.html`](docs/index.html) on `main`,
with diagrams and three short explainer videos (also in both languages). Serve it
locally with `python3 -m http.server 8765 --directory docs`. The video sources live in
[`video/`](video/README.md).

## Features

- **Hide selected apps**, or the reverse: **show only selected apps**.
- **Reveal hotkey** `⌃⌥⌘B` toggles the hidden apps on and off without stopping the share.
- **Crop out Dock and menu bar** so running apps cannot be spotted there (on by default).
- **Hide notification banners** (on by default).
- Saved apps are stored by bundle ID, so you can add apps that are not running (`Add…`).
- Every launch starts with the selected apps hidden.
- **Dock icon** opens the Stage window. Turn off **Show icon in Dock** to keep Backstage
  in the menu bar only (and out of the `⌘⇥` app switcher).

## Requirements

- macOS 15 or later
- Xcode command line tools (Swift 6)

## Build and run

```bash
./scripts/build-app.sh
open build/Backstage.app
```

The script signs with your first `Apple Development` or `Developer ID Application`
identity (override with `BACKSTAGE_SIGN_IDENTITY`). Without one it falls back to
ad-hoc signing, and macOS asks for Screen Recording permission again after every
rebuild.

### App icon

The icon is drawn in code by `scripts/make-icon.swift` (original artwork, no SF
Symbols). To regenerate `Resources/AppIcon.icns` after changing it:

```bash
swift scripts/make-icon.swift /tmp/AppIcon.iconset
iconutil -c icns /tmp/AppIcon.iconset -o Resources/AppIcon.icns
```

## First run checklist

1. Click the masks icon in the menu bar, then **Open Stage**.
2. macOS asks for **Screen Recording** permission. Grant it in System Settings,
   then click **Relaunch** in the Backstage menu.
3. Open **Open Stage** again: the window should mirror your screen without the Dock
   and menu bar.
4. Tick an app under **Apps to hide**. Confirm it disappears from the Stage window.
5. Press `⌃⌥⌘B`: the app appears. Press it again: it is gone.
6. Quit a hidden app, then launch it again while the Stage is open. Confirm it never
   shows up in the Stage window.
7. Cover the Stage window with other windows (or move it to a second display) and
   confirm the call app still receives a live image. Do not minimize it.
8. In your video call, share the **Backstage Stage** window (not the entire screen).

## How it works

- `CaptureEngine` builds an `SCContentFilter` that excludes Backstage itself, the
  hidden apps and optionally the notification UI (or, in "show only" mode, includes
  only the selected apps). It crops with `sourceRect` set to the screen's visible frame.
- Filter changes are applied live with `updateContentFilter`, no restart.
- **Fail closed:** any restricting change, and any launch of a hidden app, blacks out
  the Stage until the new filter is active. Errors stop the stream and show a
  neutral placeholder, never an unfiltered frame.
- The blackout for a hidden app starts on `willLaunchApplication`, before the app
  shows any window, and ends once the app is part of an applied filter.
- A one-second refresh rebuilds the filter as a safety net; it only touches the
  stream when the filter or configuration actually changed.
- Backstage holds a latency-critical process activity while capturing, so App Nap
  does not throttle it when the Stage window is covered.
- The hotkey uses Carbon `RegisterEventHotKey`, which needs no Accessibility permission.

## Known limitations

- Only the shared **Stage window** is filtered. If you share the entire screen in
  the call app, everything is visible as usual.
- The `⌘⇥` app switcher and Mission Control are not cropped. If you open them while
  sharing, hidden apps can show up.
- The Dock and menu bar are hidden by cropping to the screen's visible frame. With
  Dock auto-hide on, the visible frame covers almost the whole screen, so a Dock that
  pops up while sharing is visible. Keep the Dock always shown while you share.
- If a hidden app takes more than 10 seconds after launch to appear in
  ScreenCaptureKit's app list, the blackout ends and a late window is only caught by
  the one-second refresh, so it could show briefly.
- Notification banner hiding relies on excluding `com.apple.notificationcenterui`.
  This has not been verified on every macOS version.
- Backstage only changes what is visible in the screen share. It does not hide
  anything from device management or monitoring software.
