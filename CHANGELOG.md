# Changelog

All notable changes to Tessellarium are listed here. Versions follow [Semantic Versioning](https://semver.org/). Downloads are on the [Releases](https://github.com/stelmach-systems/tessellarium/releases) page.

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
