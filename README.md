<div align="center">

<img src="docs/assets/banner.svg" alt="Tessellarium: custom window zones for macOS" width="100%">

# Tessellarium

**Custom window zones for macOS. Split any monitor, especially a 49" ultrawide, into your own layout and snap windows into it with one drag or one shortcut.**

Free & open source · native Swift · menu bar app · no tracking

**English** · [Polski](docs/i18n/README.pl.md) · [Deutsch](docs/i18n/README.de.md) · [Español](docs/i18n/README.es.md) · [Italiano](docs/i18n/README.it.md) · [Français](docs/i18n/README.fr.md) · [Português](docs/i18n/README.pt-BR.md) · [Українська](docs/i18n/README.uk.md) · [日本語](docs/i18n/README.ja.md) · [简体中文](docs/i18n/README.zh-CN.md) · [한국어](docs/i18n/README.ko.md)

[For everyone](#for-everyone) · [For developers](#for-developers) · [FAQ](#faq)

**New in 1.1.0:** ⌨️ Keyboard Manager, key and shortcut remapping with a ready **Windows → Mac** template. [Release notes](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Changelog](CHANGELOG.md)

</div>

---

## For everyone

### What is Tessellarium?

macOS can put a window on the left or right half of the screen. On a big or ultrawide monitor that is not enough: you want three, four or five areas, a wide one in the middle and narrow ones on the sides. Tessellarium lets you draw those areas (**zones**) once and then drop windows into them instantly.

<img src="docs/assets/how-it-works.svg" alt="Hold Shift while dragging a window: glass zones appear and the window snaps into the highlighted zone" width="100%">

### What you can do

- 🪟 **Snap by dragging.** Hold **⇧ Shift** while dragging a window by its title bar. Zones appear; release over one and the window fills it.
- 🧩 **Span several zones.** Also hold **⌘ Command** and sweep across zones, or drop the window in the gap between two zones.
- ⌨️ **Snap with the keyboard.** Move, stretch and fill windows without touching the mouse.
- 🎨 **Design your own layouts.** Columns, rows, grids, a wide focus area or a completely free canvas. Move and resize zones; edges snap to each other.
- 🖥️ **One layout per monitor.** The ultrawide gets three columns, the laptop screen two halves. Switch from the menu bar in one click.
- ⌨️ **Keyboard Manager.** Remap any key or shortcut, everywhere or per app. Ready templates: **Windows → Mac** (Ctrl+C/V/X/Z, Home/End, Ctrl+arrows, Alt+Tab, Alt+F4, Win key for Spotlight), Ctrl ↔ ⌘ swap, PC keyboard on a Mac and developer text navigation. Terminals and virtual machines keep the Mac layout.
- 🔒 **Private by design.** Collects nothing, needs no account, keeps settings in one local file.
- 🌍 **English and Polish interface**, following your macOS language (can be changed in Settings).
- 🔔 **Update notifications.** Once a day the app checks GitHub Releases; when a new version is out you get a macOS notification and a banner in the menu. Nothing installs by itself, and you can turn it off in Settings.

<img src="docs/assets/layouts.svg" alt="Built-in layout templates: focus center, three columns, center with split sides, four columns, grid" width="100%">

### Install

> Requirements: macOS 14 Sonoma or newer (Apple silicon or Intel).

Download the latest `Tessellarium-x.y.z.zip` from [Releases](https://github.com/stelmach-systems/tessellarium/releases), unzip it and drag **Tessellarium.app** into Applications. The app is signed but not notarized by Apple, so the first time right-click it and choose **Open** (or go to System Settings → Privacy & Security → **Open Anyway**). Prefer to build it yourself? It takes two minutes:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

On first launch, allow **Accessibility** access: *System Settings → Privacy & Security → Accessibility → Tessellarium*. macOS requires this for any app that moves other apps' windows.

### Keyboard shortcuts

| Shortcut | Action |
|---|---|
| ⇧ + drag | Show zones and snap the window |
| ⇧ ⌘ + drag | Span several zones |
| ⌃ ⌥ ← / → | Move the window to the previous / next zone (continues onto the next monitor) |
| ⌃ ⌥ ⇧ ← / → | Stretch the window over the neighbouring zone |
| ⌃ ⌥ 1 … 9 | Put the window into zone 1–9 |
| ⌃ ⌥ ↩ | Fill the whole screen |
| ⌃ ⌥ E | Open the layout editor |

The drag keys can be changed in *Settings → Zones*.

---

## For developers

### Architecture

<img src="docs/assets/modules.svg" alt="Architecture: menu bar app, module registry with shared services, Zones and Keyboard Manager modules" width="100%">

Tessellarium is a native **Swift 5.9, SwiftUI + AppKit** menu bar app built as a Swift Package. It is designed as a suite: every tool is a **module** that plugs into a shared core (settings, permissions, hotkeys, UI kit).

```
Sources/Tessellarium
├── App/            AppDelegate, status item, popover, windows
├── Core/           TessellariumModule + ModuleRegistry, SettingsStore (JSON),
│                   Permissions, HotKeyCenter (Carbon), AX (Accessibility API),
│                   ScreenGeometry, UpdateChecker (GitHub Releases), Benchmark
├── UI/             glass design kit, menu bar popover, settings
├── Modules/Zones/  models, templates, geometry, DragMonitor (CGEventTap),
│                   overlay, layout editor, settings
└── Modules/Keyboard/ rule models, templates, RemapCore (pure logic),
                    KeyboardEngine (HID CGEventTap on its own thread), settings
```

**How Keyboard Manager works**

An active `CGEventTap` at the HID level runs on its own thread, so a busy main thread never slows typing. Each key event goes through `RemapCore`, a pure state machine with unit tests: rules match the keys you physically press, a remapped key is re-created with `CGEvent(keyboardEventSource:)` so its characters match the new key, and modifier swaps rewrite only the events no rule claimed. Rules are compiled per frontmost app, so per-app exceptions cost nothing while typing. In password fields macOS turns on secure input and hides keys from every tap, so remapping pauses there.

**How Zones works**

1. A listen-only `CGEventTap` watches left-mouse drags. On the first drag event it finds the window under the cursor (`AXUIElementCopyElementAtPosition`) and confirms the window is really moving, not being resized and not selecting text.
2. While the modifier is held, the cursor is hit-tested against cached zone rectangles; a click-through `NSPanel` draws the zones with `NSVisualEffectView` blur.
3. On mouse-up the window is resized and moved with `AXUIElementSetAttributeValue` (size → position → size, which handles moves across monitors).
4. Zones are stored as fractions (0…1) of the usable screen area, so one layout fits any resolution. Layouts are assigned per display UUID.

**Add a module**

```swift
@MainActor
final class MyModule: TessellariumModule {
    let id = "my-module"; let name = "My Module"
    let symbol = "sparkles"; let summary = "…"
    let enabledByDefault = true
    func start() { /* hotkeys, observers */ }
    func stop()  { /* tear down */ }
    func makeSettingsView() -> AnyView { AnyView(Text("…")) }
    func makeMenuSection() -> AnyView? { nil }
}
// AppDelegate.applicationDidFinishLaunching:
registry.register(MyModule())
```

### Build, test, benchmark

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` signs with a stable local identity when one exists, so the Accessibility permission survives rebuilds; otherwise it signs ad-hoc. Set `SIGN_IDENTITY` to choose one. `--bench` runs the drag path 6 000 times and prints JSON.

### Performance (Apple silicon, release build)

| Metric | Result |
|---|---|
| CPU when idle | 0 % (no polling once permission is granted) |
| Memory when idle | ≈ 30 MB |
| Zone hit-testing per drag event | ≈ 0.2 µs (a 120 Hz frame is 8 300 µs) |
| Whole drag handler per event | 0.003–0.03 ms |
| Overlay redraw when the highlight changes | ≈ 1 ms |
| Leaks in app code (`leaks --atExit`) | 0 |
| Tests | 71 unit and performance tests |

### Privacy & security

- No analytics, no telemetry. The only network call is an optional, anonymous daily check of GitHub Releases for a new version (switch it off in Settings).
- Settings live in `~/Library/Application Support/Tessellarium/settings.json`.
- Accessibility access is used only to read and set window position and size.

### Contributing

Issues and pull requests are welcome. Please run `swift test` before opening a pull request.

---

## FAQ

**How do I snap windows into custom zones on a Mac?**  
Install Tessellarium, allow Accessibility access, then hold ⇧ Shift while dragging a window. Pick or design a layout in the layout editor (⌃⌥E).

**Is there a FancyZones alternative for macOS?**  
Yes. Tessellarium brings the same idea, custom zone layouts with drag-to-snap and multi-zone spanning, to the Mac as a native, free and open-source app.

**How do I split a 49-inch ultrawide monitor into three or more areas?**  
Pick the *Focus center* or *3 / 4 columns* template, or draw your own layout, and assign it to the ultrawide display from the menu bar.

**How is it different from Rectangle, Magnet, Moom or Loop?**  
Those are great tools built mostly around preset positions such as halves and thirds. Tessellarium is built around your own zone layouts per monitor, with a visual editor and drag-and-drop snapping, which matters most on large and ultrawide screens.

**Does it work with several monitors?**  
Yes. Each display has its own layout, and ⌃⌥←/→ moves a window to the next monitor after the last zone.

**Does it collect any data?**  
No. The only thing it sends is an anonymous daily request to GitHub asking for the latest version number, and you can turn that off.

---

## License

[MIT](LICENSE) © 2026 stelmach-systems

*Tessellarium is an independent project. It is inspired by zone-based window managers such as Microsoft PowerToys FancyZones, but it is not affiliated with, endorsed by or sponsored by Microsoft. PowerToys and FancyZones are trademarks of Microsoft Corporation. macOS is a trademark of Apple Inc.*
