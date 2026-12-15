# Changelog

All notable changes to Tessellarium are listed here. Versions follow [Semantic Versioning](https://semver.org/). Downloads are on the [Releases](https://github.com/stelmach-systems/tessellarium/releases) page.

## 1.5.0

### Added

- **Workspaces**, a new module that saves a set of apps with the places of their windows and opens it all again with one shortcut.
  - **Save current windows as a workspace** (menu bar menu, or **Save current windows** in *Settings → Workspaces*) records each visible app's front window: its monitor, the Zones zone or zones it covers (or a position relative to the screen when it isn't in a zone), plus each monitor's zone layout.
  - Open a workspace from the menu or with Ctrl + Option + Shift + 1…9 (PC keyboard: Ctrl + Alt + Shift + 1…9). Apps that aren't running start, hidden apps are shown, minimized windows come back, and every window moves into its zone.
  - If a saved monitor isn't connected, its windows go to the monitor in the same position from left to right (else the first monitor).
  - Per workspace in *Settings → Workspaces*: rename, reorder (the order sets the number), **Add app…**, choose each app's placement (zones, **Custom position** or **Where the app opens it**), **Replace with current windows**, **Set zone layouts**, **Hide other apps**, delete. The shortcuts can be turned off.
  - Uses the Accessibility permission Zones already has; nothing new to grant.
- With Workspaces, all six planned tools are in: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename and Workspaces.
- 115 unit and performance tests (was 105).

## 1.4.0 (2026-12-15)

### Added

- **PowerRename**, a new module for renaming many files at once with a preview before anything changes.
  - Three ways to open it: select files in Finder and press Ctrl + Option + R (PC keyboard: Ctrl + Alt + R); right-click in Finder → Services (or Quick Actions) → **Rename with Tessellarium**; or the menu bar menu → **Rename files…** and drag files in.
  - Search and replace as plain text or with regular expressions and groups ($1, $2); match case and all occurrences switches.
  - Numbering with `{n}` in the replacement (e.g. `Photo {n}`), with start, step and digits (001, 002…).
  - Apply to name only, extension only, or both; letter case: lowercase, UPPERCASE, Title Case, Sentence case; rename files, folders or both.
  - Live preview of every new name. Names that would clash or that macOS doesn't accept (empty, containing / or :, too long) are marked and skipped, so nothing is overwritten.
  - Safe two-phase rename through temporary names, so swaps (a → b, b → a) and case-only changes (photo.JPG → photo.jpg) work; on failure the item is moved back. **Undo** restores the last rename.
  - Reading the Finder selection asks once for the Automation permission for Finder.
- 105 unit and performance tests (was 93).

## 1.3.0 (2026-12-15)

### Added

- **Always On Top**, a new module that keeps a chosen window in view. macOS has no public API to pin another app's window, so there are two modes:
  - **On top** (Ctrl + Option + T on the clicked window): the real window stays fully usable; Tessellarium raises it again (Accessibility `AXRaise`) whenever another app or window comes forward, plus a 1-second safety check, and never while a mouse button is held. A click-through coloured frame marks it (violet by default; colour and width adjustable, can be turned off). The same shortcut unpins.
  - **Live preview** (Ctrl + Option + Shift + T): a floating, view-only live copy of the window (ScreenCaptureKit, 30 fps) above everything, full-screen apps included. Movable, resizable with a fixed aspect ratio, close button on hover, double-click jumps to the original, opacity adjustable. Needs the Screen Recording permission, asked on first use.
  - Several windows can be pinned; they are listed in the menu bar menu with unpin buttons, and closed windows drop off automatically. The other shortcut on a pinned window switches its mode.
- 93 unit and performance tests (was 87).

## 1.2.0 (2026-12-15)

### Added

- **Mouse Utilities**, a new module for big and multiple monitors, presentations and screen recordings:
  - **Find my mouse**: dims the screen and leaves a bright circle around the pointer. Start it by pressing Ctrl twice, shaking the mouse, or Ctrl + Option + Shift + F (choose in settings). It goes away on a click, a key press or after 3 seconds without movement.
  - **Click highlighter**: a coloured ring on every click (left yellow, right pink; colours and size adjustable). Ctrl + Option + Shift + H.
  - **Crosshairs**: lines across all screens meeting at the pointer (colour, thickness, opacity and gap adjustable). Ctrl + Option + Shift + P.
  - No extra permission beyond Accessibility; the effects let clicks through and exist only while shown.
- **Show keys as** in *Settings → General*: Mac names (Ctrl + Option + Shift + H, default), Windows names (Ctrl + Alt + Shift + H) or Mac symbols (⌃⌥⇧H).

### Changed

- Keyboard Manager **Windows → Mac**: Ctrl + any letter, digit or punctuation key (with or without Shift) now works as Cmd, e.g. Ctrl+R, Ctrl+L, Ctrl+Shift+T, Ctrl+Shift+N. Ctrl+H and Ctrl+Q are left alone (⌘H hides, ⌘Q quits), and Ctrl + Option shortcuts are untouched. Rule sets added from the template earlier get the new rule automatically.
- 87 unit and performance tests (was 71).

### Fixed

- The keyboard tap no longer switches off and on right after launch.

## 1.1.0 (2026-12-15)

### Added

- **Keyboard Manager**, a new module: remap any key or shortcut, everywhere or per app.
  - Ready templates: **Windows → Mac** (Ctrl+C/V/X/Z/Y/A/S/F/N/O/P/T/W as ⌘, Home/End, Ctrl+arrows, Ctrl+Backspace, Alt+Tab, Alt+F4, Win key alone for Spotlight, Print Screen and Win+Shift+S for screenshots), **Swap ⌃ and ⌘**, **PC keyboard on a Mac** (left Alt ↔ Win, right Alt/AltGr untouched) and **Developer: text navigation**.
  - Custom remaps with a key recorder, "modifier tapped alone" actions, one-side modifier swaps and the option to turn a key off.
  - Per-app exceptions (*Off in* / *Only in*); terminals and virtual machines keep the Mac layout by default.
  - Runs on its own HID event-tap thread, so typing stays fast. Pauses in password fields (macOS secure input).
  - Needs the macOS **Input Monitoring** permission; it never stores, logs or sends keystrokes.
- 71 unit and performance tests (was 40).

## 1.0.0 (2026-12-15)

First public release.

### Added

- **Zones** module: custom window zones with Shift-drag snapping, multi-zone spanning (Shift+Command or dropping between zones) and keyboard shortcuts (⌃⌥ arrows, ⌃⌥1…9, ⌃⌥↩).
- Layout editor with templates (columns, rows, grid, focus center, center with sides, free canvas), edge snapping and spacing; one layout per monitor; ready layouts per screen type (standard, 21:9, 32:9).
- Favourite layouts and manual ordering in the menu.
- **Update notifications**: an optional, anonymous daily check of GitHub Releases; a dot on the menu bar icon, a banner with **Download** and **Skip this version**, and one macOS notification per version. Nothing installs by itself. Switch it off in *Settings → General → Updates*.
- English and Polish interface, following the macOS language.
- App icon and menu bar icon.

### Fixed

- Reliable Shift-drag detection, including Finder windows, and automatic retry after the Accessibility permission is granted.
