# Changelog

## 1.1.0 (2026-12-15)

- **Keyboard Manager**, a new module: remap any key or shortcut, everywhere or per app.
  - Ready templates: **Windows → Mac** (Ctrl+C/V/X/Z, Home/End, Ctrl+arrows, Alt+Tab, Alt+F4, Win key for Spotlight), Ctrl ↔ ⌘ swap, PC keyboard on a Mac and developer text navigation.
  - Custom remaps, modifier tap and swap rules, per-app exceptions; terminals and virtual machines keep the Mac layout.
  - Runs on its own event-tap thread, so typing stays fast; pauses in password fields (macOS secure input).
- 71 unit and performance tests (was 40).

## 1.0.0

- First public release: custom window zones with drag-to-snap, multi-zone spanning, keyboard shortcuts, a layout editor and one layout per monitor; English and Polish interface; optional update notifications.
