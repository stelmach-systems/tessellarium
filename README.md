<div align="center">

<img src="docs/assets/banner.svg" alt="Tessellarium: free PowerToys-style tools for macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Free PowerToys-style tools for macOS: window zones for big and ultrawide monitors, Windows shortcuts on the Mac, mouse helpers, windows that stay on top, batch file renaming and app workspaces.**

Free & open source · native Swift · menu bar app · no tracking

**English** · [Polski](docs/i18n/README.pl.md) · [Deutsch](docs/i18n/README.de.md) · [Español](docs/i18n/README.es.md) · [Italiano](docs/i18n/README.it.md) · [Français](docs/i18n/README.fr.md) · [Português](docs/i18n/README.pt-BR.md) · [Українська](docs/i18n/README.uk.md) · [日本語](docs/i18n/README.ja.md) · [简体中文](docs/i18n/README.zh-CN.md) · [한국어](docs/i18n/README.ko.md)

[For everyone](#for-everyone) · [For developers](#for-developers) · [FAQ](#faq)

**New in 1.5.0:** 🗂️ Workspaces: save the apps you work with and where their windows sit, then open the whole set into its zones with Ctrl + Option + Shift + 1…9. With it, all six planned tools are here. [Release notes](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Changelog](CHANGELOG.md)

</div>

---

## For everyone

### What is Tessellarium?

Tessellarium is a free, open-source menu bar app that brings **PowerToys-style tools to the Mac**. Instead of a separate app for every small fix, you get one app with several tools (modules) and switch on only the ones you need: arrange windows into zones, use Windows keyboard shortcuts, find the mouse pointer, keep a window on top, rename many files at once and open a whole set of apps, each in its place, with one shortcut.

<img src="docs/assets/suite.svg" alt="Tessellarium modules: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename and Workspaces" width="100%">

| | Module | What it does | Try it |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Split any monitor, especially an ultrawide, into your own zones and snap windows into them. | Hold **Shift** while dragging a window |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Remap keys and shortcuts. The **Windows → Mac** template makes Ctrl+C, Ctrl+V, Alt+Tab and Home/End work as on a PC. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Find the pointer on a big screen, highlight your clicks, show crosshairs. | Press **Ctrl** twice |
| 📌 | **[Always On Top](#always-on-top)** | Keep a window above the others, or float a live picture-in-picture preview of it. | Click a window, then **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Rename many files at once: search and replace, regular expressions, numbering, letter case, with a live preview and Undo. | Select files in Finder, then **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Save a set of apps and where their windows sit, then open them all into their zones with one shortcut. | Menu → **Save current windows as a workspace**, then **Ctrl + Option + Shift + 1** |

### One app, many tools

- 🧰 **Pick your tools.** Every module can be switched on or off in Settings, and they all live under one menu bar icon.
- 🔒 **Private by design.** Collects nothing, needs no account, keeps settings in one local file.
- 🌍 **English and Polish interface**, following your macOS language (can be changed in Settings).
- 🔔 **Update notifications.** Once a day the app checks GitHub Releases; when a new version is out you get a macOS notification and a banner in the menu. Nothing installs by itself, and you can turn it off in Settings.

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

### Zones

macOS can put a window on the left or right half of the screen. On a big or ultrawide monitor that is not enough: you want three, four or five areas, a wide one in the middle and narrow ones on the sides. Tessellarium lets you draw those areas (**zones**) once and then drop windows into them instantly.

<img src="docs/assets/how-it-works.svg" alt="Hold Shift while dragging a window: glass zones appear and the window snaps into the highlighted zone" width="100%">

- 🪟 **Snap by dragging.** Hold **⇧ Shift** while dragging a window by its title bar. Zones appear; release over one and the window fills it.
- 🧩 **Span several zones.** Also hold **⌘ Command** and sweep across zones, or drop the window in the gap between two zones.
- ⌨️ **Snap with the keyboard.** Move, stretch and fill windows without touching the mouse.
- 🎨 **Design your own layouts.** Columns, rows, grids, a wide focus area or a completely free canvas. Move and resize zones; edges snap to each other.
- 🖥️ **One layout per monitor.** The ultrawide gets three columns, the laptop screen two halves. Switch from the menu bar in one click.

<img src="docs/assets/layouts.svg" alt="Built-in layout templates: focus center, three columns, center with split sides, four columns, grid" width="100%">

### Keyboard Manager

Keyboard Manager changes what keys and shortcuts do, in every app or only in the ones you choose. It is made for people who switch between Windows and a Mac every day, or who use a PC keyboard with a Mac.

**Get started in three steps**

1. Open *Settings → Keyboard Manager* and click **Add** next to a template, for example **Windows → Mac**.
2. Allow **Input Monitoring**: *System Settings → Privacy & Security → Input Monitoring → Tessellarium*. The module retries by itself as soon as access is granted.
3. Done. Ctrl+C copies, Home jumps to the start of the line, Alt+Tab switches apps.

| Template | What it does |
|---|---|
| **Windows → Mac** | **Ctrl + any letter, digit or punctuation key** works like ⌘ Cmd, with or without Shift: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R reload, Ctrl+L address bar, Ctrl+T/W tabs, Ctrl+Shift+T reopen a tab, Ctrl+Shift+N private window and so on. Two exceptions: Ctrl+H and Ctrl+Q, because ⌘H hides and ⌘Q quits an app. Ctrl+Y redoes. Shortcuts with Ctrl + Option (like the Zones ones) are left alone. Home/End and Ctrl+Home/End move as on a PC, Ctrl+←/→ jump by word, Ctrl+Backspace deletes a word, Alt+Tab switches apps, Alt+F4 closes the window, the Win key alone opens Spotlight, Print Screen and Win+Shift+S take screenshots. Terminals and virtual machines keep the Mac layout. Rule sets you added earlier get the new Ctrl rule automatically. |
| **Swap ⌃ and ⌘** | Control and Command trade places everywhere, clicks included. The simplest way to make Ctrl work as on a PC. |
| **PC keyboard on a Mac** | Left Alt and Win trade places, so ⌘ sits next to the space bar as on a Mac keyboard. Right Alt (AltGr) stays, so accented letters type as before. |
| **Developer: text navigation** | Only PC-style text movement: Home/End, Ctrl+Home/End, Ctrl+arrows and Ctrl+Backspace. ⌘ shortcuts stay as on a Mac. |

- **Your own remaps.** Click **Custom remap**, record the key or shortcut you press, then the one it should send, or turn the key off. A modifier can also do something when tapped alone (⌘ alone opens Spotlight), and modifiers can be swapped on one side of the keyboard only.
- **Per-app exceptions.** Every rule set has *Off in* and *Only in* app lists. Sets higher in the list win.
- **Good to know.** In password fields macOS turns on secure input and hides the keyboard from every app, so remaps pause there. Caps Lock, fn/🌐 and Touch ID can't be remapped. Rules match the keys you physically press.

### Mouse Utilities

Three small helpers for big and multiple monitors, presentations and screen recordings. Turn them on and adjust them in *Settings → Mouse Utilities*; the highlighter and crosshairs also have switches in the menu bar menu.

| Tool | What it does | How to start it |
|---|---|---|
| 🔦 **Find my mouse** | Dims the screen and leaves a bright circle around the pointer. It goes away on a click, a key press or after 3 seconds without movement. Circle size and dimming are adjustable. | Press **Ctrl** twice, shake the mouse, or press **Ctrl + Option + Shift + F** (PC keyboard: Ctrl + Alt + Shift + F). Choose one in settings. |
| 🟡 **Click highlighter** | A coloured ring on every click: yellow for the left button, pink for the right. Colours and size are adjustable. | **Ctrl + Option + Shift + H** (PC keyboard: Ctrl + Alt + Shift + H) turns it on and off. |
| ➕ **Crosshairs** | Lines across all screens that meet at the pointer. Colour, thickness, opacity and the gap around the pointer are adjustable. | **Ctrl + Option + Shift + P** (PC keyboard: Ctrl + Alt + Shift + P) turns it on and off. |

Find my mouse is on from the start (press Ctrl twice); the highlighter and crosshairs start switched off. The effects let clicks pass through, exist only while they are shown and need no permission beyond Accessibility.

### Always On Top

Keep a window in view while you work in others: a video call, a chat, notes, a build log or a video. macOS has no public way for an app to pin another app's window, so Tessellarium offers two modes.

| Mode | What it does | Shortcut |
|---|---|---|
| 📌 **On top** | The real window stays fully usable. Whenever another window comes forward, Tessellarium brings the pinned one back on top (it can be covered for a split second). A coloured frame marks it. | Click the window, then **Ctrl + Option + T** (PC keyboard: Ctrl + Alt + T). The same shortcut unpins it. |
| 🖼️ **Live preview** | A floating, view-only live copy of the window (picture in picture) above everything, even full-screen apps. Starts in the top-right corner; drag to move, resize with a fixed shape, close button on hover, double-click to jump to the original. | Click the window, then **Ctrl + Option + Shift + T** (PC keyboard: Ctrl + Alt + Shift + T). |

- You can pin several windows. They are listed in the menu bar menu with an unpin button, and closed windows drop off by themselves. Pressing the other shortcut on a pinned window switches its mode.
- Nothing is raised while you hold a mouse button, so dragging and selecting are never interrupted.
- *Settings → Always On Top*: frame on or off, its colour (violet by default) and width, preview opacity, shortcuts on or off.
- **Live preview** needs the **Screen Recording** permission, asked the first time you use it: *System Settings → Privacy & Security → Screen & System Audio Recording → Tessellarium*. **On top** needs only Accessibility.

### PowerRename

Rename tens or hundreds of files in one go, for example holiday photos, invoices or export files, and see every new name before anything changes.

**Three ways to start**

1. Select files in Finder and press **Ctrl + Option + R** (PC keyboard: Ctrl + Alt + R). The first time, macOS asks whether Tessellarium may control Finder (it only reads which files are selected).
2. In Finder, right-click → **Services** (or **Quick Actions**) → **Rename with Tessellarium**.
3. From the Tessellarium menu → **Rename files…**, then drag files into the window or click **Add files…**.

| Option | What it does |
|---|---|
| **Search for / Replace with** | Plain text by default. Turn on **Regular expressions** to use patterns and groups (`$1`, `$2`). **Match case** and **All occurrences** are switches. |
| **{n}** numbering | Put `{n}` in *Replace with* (e.g. `Photo {n}`) to number the files. Choose the start, the step and the digits (001, 002…). |
| **Apply to** | Name only, Extension only, or Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case or Sentence case. |
| **Files / Folders** | Choose whether files, folders or both are renamed. |

- **Live preview.** Every row shows the current and the new name. Names that would clash or that macOS doesn't accept are marked and skipped, so nothing is ever overwritten.
- **Safe rename and Undo.** Each file first gets a temporary name and then its final one, so swaps (a → b, b → a) and case-only changes (photo.JPG → photo.jpg) work. **Undo** restores the last rename.

### Workspaces

Save the apps you use for one kind of work, for example code, a browser and a chat, together with the monitor and zone of each window. Later, one shortcut opens the missing apps and puts every window back.

**How to use it**

1. Arrange your windows as you like them, best into Zones.
2. In the Tessellarium menu click **Save current windows as a workspace** (or **Save current windows** in *Settings → Workspaces*). For every visible app Tessellarium remembers its front window: the monitor, the zone or zones it covers (or its position if it isn't in a zone) and each monitor's zone layout.
3. Later press **Ctrl + Option + Shift + 1…9** (PC keyboard: Ctrl + Alt + Shift + 1…9), or pick the workspace in the menu. Apps that aren't running start, hidden and minimized windows come back, and every window moves into its zone.

- **Edit it in *Settings → Workspaces*:** rename it, move it up or down (its place in the list is its number 1…9), **Add app…**, choose where each app goes (a zone, **Custom position** or **Where the app opens it**), **Replace with current windows**, or delete it.
- **Options per workspace:** **Set zone layouts** also switches each monitor to the saved zone layout; **Hide other apps** hides every app that isn't part of the workspace.
- **Different monitors?** If a saved monitor isn't connected, its windows go to the monitor in the same place from left to right. The shortcuts can be turned off in *Settings → Workspaces*.

### Updates

Once a day Tessellarium asks GitHub Releases, anonymously, whether a newer version exists. When one does, a dot appears on the menu bar icon, the menu shows what changed with **Download** and **Skip this version**, and you get one macOS notification per version. Nothing downloads or installs by itself: **Download** opens the release page, and you replace the app in Applications. Your settings and layouts stay. Turn the daily check or the notification off, or click **Check now**, in *Settings → General → Updates*.

### Keyboard shortcuts

The symbols are Mac key names. Here is what each one means and which key it is on a Windows (PC) keyboard:

| Symbol | Mac key | PC keyboard |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

With the *PC keyboard on a Mac* template, left Alt and Win swap places, so ⌘ becomes the key next to the space bar.

Inside the app you choose how shortcuts are written: *Settings → General → Show keys as* → **Mac names** (Ctrl + Option + Shift + H, the default), **Windows names** (Ctrl + Alt + Shift + H) or **Mac symbols** (⌃⌥⇧H).

| Shortcut | Action |
|---|---|
| ⇧ Shift + drag | Show zones and snap the window |
| ⇧ ⌘ + drag<br><sub>Shift + Command + drag · PC: Shift + Win + drag</sub> | Span several zones |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Move the window to the previous / next zone (continues onto the next monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Stretch the window over the neighbouring zone |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Put the window into zone 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Fill the whole screen |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Open the layout editor |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Find my mouse (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Turn the click highlighter on / off |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Turn the crosshairs on / off |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Pin / unpin the clicked window on top (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Live preview of the window, above everything |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Rename the files selected in Finder (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Open workspace 1…9 (Workspaces) |

The drag keys can be changed in *Settings → Zones*.

---

## For developers

### Architecture

<img src="docs/assets/modules.svg" alt="Architecture: menu bar app, module registry with shared services, Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename and Workspaces modules" width="100%">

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
├── Modules/Keyboard/ rule models, templates, RemapCore (pure logic),
│                   KeyboardEngine (HID CGEventTap on its own thread), settings
├── Modules/Mouse/  MouseLogic (pure: double tap, shake, crosshair geometry),
│                   click-through overlays, settings
├── Modules/OnTop/  pin list (pure), AXRaise keeper, border panel,
│                   LivePreview (ScreenCaptureKit), settings
├── Modules/Rename/ RenameEngine (pure), two-phase mover, Finder selection,
│                   rename window, Finder Service
└── Modules/Workspaces/ WorkspacePlanner (pure), capture, WorkspaceRunner
                    (launch, unhide, place into zones), settings
```

**How Keyboard Manager works**

An active `CGEventTap` at the HID level runs on its own thread, so a busy main thread never slows typing. Each key event goes through `RemapCore`, a pure state machine with unit tests: rules match the keys you physically press, a remapped key is re-created with `CGEvent(keyboardEventSource:)` so its characters match the new key, and modifier swaps rewrite only the events no rule claimed. Rules are compiled per frontmost app, so per-app exceptions cost nothing while typing. In password fields macOS turns on secure input and hides keys from every tap, so remapping pauses there.

**How Mouse Utilities works**

`NSEvent` monitors watch the mouse and modifier keys only while a tool needs them. The pure, unit-tested `MouseLogic` spots a double Ctrl press and a mouse shake and computes the crosshair lines. Each effect is a borderless, click-through `NSPanel` (`ignoresMouseEvents`) per screen that exists only while it is visible, so nothing is drawn when the tools are idle.

**How Always On Top works**

macOS gives apps no public API to change another app's window level. **On top** therefore re-raises the real window with `AXRaise` whenever another app is activated or a window comes forward, plus a 1-second safety check, and pauses while a mouse button is down. The frame is a click-through `NSPanel` kept just above the window. **Live preview** streams the single window with ScreenCaptureKit (`SCStream`, 30 fps) into a borderless floating panel that joins every Space, full-screen ones included. Pins are matched by `CGWindowID`, so closed windows are removed automatically.

**How PowerRename works**

The pure, unit-tested `RenameEngine` computes every new name (search and replace or `NSRegularExpression`, `{n}` counter, case, name/extension split) and checks clashes per folder. Applying is two-phase: each item is moved to a hidden temporary name, then to its final name, deepest paths first so renaming a folder never breaks the paths inside it; any failure moves the item back. The Finder selection comes from a small Apple Event (Automation permission), and the Services entry is declared in `Info.plist` (`NSServices`).

**How Workspaces works**

Saving reads each running app's front standard window through the Accessibility API and turns its frame into a placement: the zones of the current Zones layout it covers, or a position relative to the screen's visible area. The pure, unit-tested `WorkspacePlanner` does this matching and picks the target monitor (saved ID, else the same index from left to right, else the first). `WorkspaceRunner` launches missing apps with `NSWorkspace`, unhides them, waits up to 10 seconds for a window, un-minimizes it and sets its frame with `AXUIElement`, just as Zones snaps a window. Workspaces are stored in the same settings JSON as everything else.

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
| Tests | 115 unit and performance tests |

### Privacy & security

- No analytics, no telemetry. The only network call is an optional, anonymous daily check of GitHub Releases for a new version (switch it off in Settings).
- Settings live in `~/Library/Application Support/Tessellarium/settings.json`.
- Accessibility access is used only to read and set window position and size.
- Keyboard Manager needs **Input Monitoring** to see key presses. It changes them as they pass and never stores, logs or sends what you type.
- Mouse Utilities needs no extra permission. Its effects let clicks pass through, are shown only on your screen and record nothing.
- Always On Top: the live preview uses Screen Recording only to show the one window you chose, on your screen. Nothing is saved or sent. The **On top** mode needs only Accessibility.
- PowerRename renames only the files you add and shows every new name first. To read the Finder selection it asks once for the **Automation** permission for Finder (*System Settings → Privacy & Security → Automation*).
- Workspaces uses the same Accessibility permission as Zones. A workspace stores only app IDs, names, monitor IDs and window positions, in your local settings file.

### Contributing

Issues and pull requests are welcome. Please run `swift test` before opening a pull request.

---

## FAQ

**How do I snap windows into custom zones on a Mac?**  
Install Tessellarium, allow Accessibility access, then hold ⇧ Shift while dragging a window. Pick or design a layout in the layout editor (⌃⌥E = Control+Option+E).

**Is there a FancyZones alternative for macOS?**  
Yes. Tessellarium brings the same idea, custom zone layouts with drag-to-snap and multi-zone spanning, to the Mac as a native, free and open-source app.

**How do I split a 49-inch ultrawide monitor into three or more areas?**  
Pick the *Focus center* or *3 / 4 columns* template, or draw your own layout, and assign it to the ultrawide display from the menu bar.

**How is it different from Rectangle, Magnet, Moom or Loop?**  
Those are great tools built mostly around preset positions such as halves and thirds. Tessellarium is built around your own zone layouts per monitor, with a visual editor and drag-and-drop snapping, which matters most on large and ultrawide screens.

**Does it work with several monitors?**  
Yes. Each display has its own layout, and ⌃⌥←/→ (Control+Option+←/→) moves a window to the next monitor after the last zone.

**Does it collect any data?**  
No. The only thing it sends is an anonymous daily request to GitHub asking for the latest version number, and you can turn that off.

**How do I use Windows keyboard shortcuts on a Mac?**  
Add the *Windows → Mac* template in Keyboard Manager. Ctrl+C/V/X/Z, Home/End, Ctrl+arrows, Alt+Tab and Alt+F4 then work as on Windows, while terminals and virtual machines keep the Mac layout.

**Is there a simpler, free alternative to Karabiner-Elements?**  
For everyday remapping, yes. Keyboard Manager gives you ready templates, a recorder for your own remaps and per-app exceptions in a normal settings window, with no config files and no system driver. Karabiner-Elements remains the tool for very complex rules.

**Can I use a PC keyboard with a Mac?**  
Yes. The *PC keyboard on a Mac* template swaps the left Alt and Win keys so ⌘ sits next to the space bar, and right Alt (AltGr) keeps typing accented letters.

**Does Keyboard Manager record what I type?**  
No. It changes key events as they pass and never saves or sends them. macOS asks for Input Monitoring because every remapping app has to see key presses.

**How do I update Tessellarium?**  
The app checks GitHub once a day and shows a dot on its menu bar icon when a new version is out. Click **Download**, then replace the app in Applications. Settings and layouts stay. All changes are listed in the [changelog](CHANGELOG.md).

**How do I find my mouse pointer on a big or ultrawide monitor?**  
Press Ctrl twice. Mouse Utilities dims the screen and shows a bright circle around the pointer. You can also shake the mouse or press Ctrl + Option + Shift + F (Ctrl + Alt + Shift + F on a PC keyboard).

**How do I highlight mouse clicks for a screen recording or presentation on a Mac?**  
Turn on the click highlighter with Ctrl + Option + Shift + H or in the menu. Every click shows a coloured ring: yellow for left, pink for right.

**Can the app show shortcuts with Windows key names?**  
Yes. In *Settings → General → Show keys as* choose Windows names (Ctrl, Alt, Win), Mac names (Ctrl, Option, Cmd) or Mac symbols (⌃ ⌥ ⌘).

**How do I keep a window always on top on a Mac?**  
Click the window and press Ctrl + Option + T (Ctrl + Alt + T on a PC keyboard). Always On Top brings it back above other windows whenever something covers it and marks it with a coloured frame. Press the same shortcut to unpin.

**Can I get picture in picture for any window on macOS?**  
Yes. Press Ctrl + Option + Shift + T on a window to float a live preview of it above everything, even full-screen apps. It is view-only; double-click it to go to the original. It needs the Screen Recording permission.

**How do I rename multiple files at once on a Mac?**  
Select the files in Finder and press Ctrl + Option + R (Ctrl + Alt + R on a PC keyboard). PowerRename opens with those files; type what to find and what to replace it with, check the preview and click **Rename**. **Undo** puts the old names back.

**Is there a PowerRename for macOS with regular expressions and numbering?**  
Yes. Tessellarium's PowerRename supports regular expressions with groups ($1, $2), `{n}` numbering with start, step and padding, letter case changes and name-only or extension-only renaming, with a live preview that skips clashes.

**How do I open a set of apps with one shortcut on a Mac?**  
Arrange the apps' windows, then click **Save current windows as a workspace** in the Tessellarium menu. Press Ctrl + Option + Shift + 1 (Ctrl + Alt + Shift + 1 on a PC keyboard) to open the first workspace: missing apps start and every window goes back to its zone.

**Is there a PowerToys Workspaces for macOS?**  
Yes. Tessellarium's Workspaces module saves apps together with their monitor and zone, and restores them with one shortcut (up to nine workspaces). It works with Zones layouts and falls back gracefully when a monitor is missing.

---

## License

[MIT](LICENSE) © 2026 stelmach-systems

*Tessellarium is an independent project. It is inspired by zone-based window managers such as Microsoft PowerToys FancyZones, but it is not affiliated with, endorsed by or sponsored by Microsoft. PowerToys and FancyZones are trademarks of Microsoft Corporation. macOS is a trademark of Apple Inc.*
