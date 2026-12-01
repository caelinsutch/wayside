# Wayside

Wayside turns two small widgets into one transit-style station sign. Put them side by side in iPhone StandBy and they read as a single sign: your text and three route bullets on the left, an arrow or icon and a clock on the right. On iPad, a full-screen Display mode shows the same sign.

It is a native SwiftUI app with a WidgetKit extension. No account, no ads, no tracking, no network calls, no third-party dependencies, and no purchases.

<p>
  <img src="docs/screenshots/iphone-display.png" alt="The sign full screen on an iPhone in landscape: Harbor St Ferry, three route bullets, an arrow and the time" width="720">
</p>

## Demos

| Editing the sign text and bullets | Arrow, icon and time format | Display mode on iPad |
|---|---|---|
| <img src="docs/gifs/edit-sign.gif" alt="Typing sign text and bullets while the preview updates" width="240"> | <img src="docs/gifs/arrow-icon-clock.gif" alt="Changing the arrow direction, time format and icon" width="240"> | <img src="docs/gifs/display-mode.gif" alt="Opening Display mode on an iPad" width="360"> |

The GIFs are Simulator recordings, sped up 2x to 3x.

## Features

- **Left widget:** sign text of up to three lines that shrinks to fit (Return chooses the line break), a rule, and exactly three route bullets.
- **Route bullets:** one or two characters each, `0-9` or `A-Z`, in one of seven preset colors or a custom color. The letter color is chosen for contrast with the fill.
- **Right widget:** an arrow in one of eight directions or an SF Symbol icon, a rule, and a clock in System, 12-Hour (with a small AM/PM) or 24-Hour format.
- **Editor:** one dark screen with a live preview of both halves and a "StandBy updated" confirmation after each change.
- **Saved signs:** up to 20, switched from the top-left of the editor. The selected sign is the one the widgets show.
- **Background color** for each widget, set independently.
- **Display mode:** the sign full screen, with Keep Screen On and Night (dims from 9 PM to 7 AM).
- **Duo layouts:** a tent layout and a book layout built from the same saved sign, chosen by screen size, intended for a foldable's outer and inner screens.

## Screenshots

| Left widget editor | Right widget editor | Icon picker | Saved signs |
|---|---|---|---|
| <img src="docs/screenshots/editor-left.png" alt="Editor with the left widget selected" width="200"> | <img src="docs/screenshots/editor-right.png" alt="Editor with the right widget selected" width="200"> | <img src="docs/screenshots/editor-icon-picker.png" alt="Icon picker in the right widget editor" width="200"> | <img src="docs/screenshots/saved-signs.png" alt="Saved signs sheet with two signs" width="200"> |

| Widgets on the Home Screen | iPad editor |
|---|---|
| <img src="docs/screenshots/home-widgets.png" alt="Both widgets side by side on the iPhone Home Screen" width="240"> | <img src="docs/screenshots/ipad-editor.png" alt="Editor on an iPad" width="420"> |

| iPad Display mode | Duo tent layout | Duo book layout |
|---|---|---|
| <img src="docs/screenshots/ipad-display.png" alt="Display mode on an iPad Pro 13-inch" width="300"> | <img src="docs/screenshots/duo-tent.png" alt="Tent layout: arrow and clock on the left, text and bullets on the right" width="300"> | <img src="docs/screenshots/duo-book.png" alt="Book layout: text and bullets on the left page, arrow and clock on the right page" width="300"> |

All screenshots are from the iOS 26.5 Simulator. The tent and book screenshots are forced with a debug launch argument (tent on an iPhone 17 Pro at 874 × 402 pt, book on an iPad Pro 13-inch at 1376 × 1032 pt), because the Simulator used had no foldable device.

## Requirements

- iOS or iPadOS 18.0 or later (the deployment target).
- Xcode 16 or later should open the project (it uses the Xcode 16 project format). It has only been built with Xcode 26.6 against the iOS 26.5 Simulator.

## Build and run

Open `Wayside.xcodeproj`, pick the `Wayside` scheme and a Simulator, and run. Or from the command line:

```sh
xcodebuild -project Wayside.xcodeproj -scheme Wayside \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
  -derivedDataPath build build

xcodebuild -project Wayside.xcodeproj -scheme Wayside \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
  -derivedDataPath build test
```

Change the destination to a Simulator you have installed (`xcrun simctl list devices`).

Debug builds accept launch arguments for screenshots: `-WaysideSide right`, `-WaysideScreen signs|display|help` and `-WaysideLayout standBy|pad|tent|book`.

## Add the widgets to StandBy

1. Charge your iPhone, turn it on its side and let it sit still.
2. When StandBy appears, swipe to the widgets view, then touch and hold a widget.
3. Tap +, search for Wayside and add **Left Widget** on the left.
4. Do the same on the right for **Right Widget**.

Both widgets can also be added to the Home Screen. Edits in the app reload the widgets, but iOS decides when they refresh.

## Run on a real device

The Simulator needs no signing. A device needs a development team and an App Group that belongs to it:

1. In Xcode, select the project, then for both the `Wayside` and `WaysideWidgets` targets open **Signing & Capabilities** and choose your **Team**.
2. Change the bundle identifiers to ones you own. The widget's must stay prefixed by the app's, for example `com.example.Wayside` and `com.example.Wayside.Widgets`.
3. Change the App Group to one of yours, for example `group.com.example.Wayside`, in all three places. They must match exactly:
   - `Config/Wayside.entitlements`
   - `Config/WaysideWidgets.entitlements`
   - `appGroup` in `Shared/SignStore.swift`
4. Build and run the `Wayside` scheme on the device.

These steps follow the usual Xcode setup and have not been tried; see below.

## Not yet verified

Everything observed so far was in the iOS 26.5 Simulator. The following has not been seen working:

- **StandBy:** the Simulator did not enter StandBy, so the sign has never been seen there, in day or night mode. The widgets were only seen on the Home Screen.
- **A real device:** nothing has run on hardware, including the signing and App Group steps above.
- **Foldable screens:** no foldable Simulator was available. The tent and book layouts were only seen forced on ordinary screens, and the size thresholds that pick them are estimates covered by unit tests only.
- **Keep Screen On and Night dimming:** the toggles work as controls, but their effect was not observed.
- **Tinted and accented widget rendering:** the widget stayed readable in the tinted Home Screen, but the code path for dropped backgrounds may not have run there.
- **In the UI:** the custom color picker, per-widget background color in the editor, duplicating and deleting signs, the 20-sign limit and three-line shrink-to-fit. The limits and persistence have unit tests.
- **Other OS versions:** iOS 18 through 26.4, and iOS 27.

## Deploying the site

`site/` is a single static page with its own copies of the images. It has no build step and makes no external requests, so upload the folder as it is:

- **Cloudflare Pages:** create a project with direct upload and drop in the `site` folder, or connect the repo with no build command and `site` as the output directory.
- **Netlify:** drag the `site` folder onto the deploy area, or set the publish directory to `site` with no build command.
- **GitHub Pages:** Pages serves only the repo root or `/docs`, so either publish `site/` with a Pages workflow or copy its contents to a branch root.

To preview locally: `python3 -m http.server -d site 8000`.

## Project layout

- `Wayside/`: the app (editor, saved signs, Display mode, Duo layouts).
- `WaysideWidgets/`: the widget extension with the Left and Right widgets.
- `Shared/`: the sign model, App Group store and sign views used by both.
- `WaysideTests/`: unit tests for validation, limits, persistence, clock text and layout choice.
- `docs/`: screenshots and GIFs for this page.
- `site/`: the landing page.
