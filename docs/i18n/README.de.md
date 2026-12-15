<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: eigene Fensterzonen für macOS" width="100%">

# Tessellarium

**Kostenlose Tools im Stil von PowerToys für macOS. Zones teilt jeden Monitor, besonders einen 49-Zoll-Ultrawide, in dein eigenes Layout und rastet Fenster mit einem Ziehen oder Kürzel ein. Keyboard Manager belegt Tasten neu und bringt Windows-Kürzel auf den Mac.**

Kostenlos & Open Source · natives Swift · Menüleisten-App · kein Tracking

[English](../../README.md) · [Polski](README.pl.md) · **Deutsch** · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Für alle](#für-alle) · [Für Entwickler](#für-entwickler) · [FAQ](#faq)

**Neu in 1.1.0:** ⌨️ Keyboard Manager, Tasten und Kurzbefehle neu belegen, mit fertiger Vorlage **Windows → Mac**. [Versionshinweise](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Changelog](../../CHANGELOG.md)

</div>

---

## Für alle

### Was ist Tessellarium?

macOS kann ein Fenster auf die linke oder rechte Bildschirmhälfte legen. Auf einem großen oder Ultrawide-Monitor reicht das nicht: Du willst drei, vier oder fünf Bereiche, einen breiten in der Mitte und schmale an den Seiten. Mit Tessellarium zeichnest du diese Bereiche (**Zonen**) einmal und legst Fenster dann sofort hinein.

Tessellarium ist eine Sammlung: Jedes Werkzeug ist ein Modul, das du ein- oder ausschaltest. **Zones** ordnet Fenster, und **Keyboard Manager** (neu in 1.1) ändert, was Tasten und Kürzel tun, zum Beispiel damit Strg+C wie unter Windows kopiert. Weitere Module sind in Arbeit.

<img src="../../docs/assets/how-it-works.svg" alt="Shift beim Ziehen eines Fensters halten: Glas-Zonen erscheinen und das Fenster rastet in der hervorgehobenen Zone ein" width="100%">

### Was du damit machen kannst

- 🪟 **Einrasten per Ziehen.** Halte **⇧ Shift**, während du ein Fenster an der Titelleiste ziehst. Die Zonen erscheinen; lass los, und das Fenster füllt die Zone.
- 🧩 **Mehrere Zonen überspannen.** Halte zusätzlich **⌘ Command** und fahre über mehrere Zonen, oder lass das Fenster in der Lücke zwischen zwei Zonen fallen.
- ⌨️ **Per Tastatur.** Fenster verschieben, strecken und maximieren, ohne die Maus zu berühren.
- 🎨 **Eigene Layouts.** Spalten, Zeilen, Raster, ein breiter Fokusbereich oder eine völlig freie Leinwand. Zonen verschieben und skalieren; Kanten rasten aneinander ein.
- 🖥️ **Ein Layout pro Monitor.** Der Ultrawide bekommt drei Spalten, der Laptop zwei Hälften. Umschalten mit einem Klick in der Menüleiste.
- ⌨️ **Keyboard Manager.** Belege jede Taste oder jedes Kürzel neu, überall oder nur in bestimmten Apps. Fertige Vorlagen: **Windows → Mac** (Strg+C/V/X/Z, Pos1/Ende, Strg+Pfeile, Alt+Tab, Alt+F4, Win-Taste für Spotlight), Strg ↔ ⌘ tauschen, PC-Tastatur am Mac und Textnavigation für Entwickler. Terminals und virtuelle Maschinen behalten die Mac-Belegung.
- 🔒 **Privat.** Sammelt nichts, braucht kein Konto, speichert die Einstellungen in einer lokalen Datei.
- 🌍 **Oberfläche auf Englisch und Polnisch**, passend zur macOS-Sprache (in den Einstellungen änderbar).
- 🔔 **Update-Hinweise.** Einmal am Tag prüft die App die GitHub-Releases; gibt es eine neue Version, erscheinen eine macOS-Mitteilung und ein Hinweis im Menü. Nichts wird automatisch installiert, und in den Einstellungen lässt es sich abschalten.

<img src="../../docs/assets/layouts.svg" alt="Integrierte Vorlagen: Fokus Mitte, drei Spalten, Mitte mit geteilten Seiten, vier Spalten, Raster" width="100%">

### Keyboard Manager

Keyboard Manager ändert, was Tasten und Kürzel tun, in allen Apps oder nur in ausgewählten. Er ist für alle gedacht, die täglich zwischen Windows und Mac wechseln oder eine PC-Tastatur am Mac nutzen.

**In drei Schritten startklar**

1. Öffne *Settings → Keyboard Manager* und klicke bei einer Vorlage, etwa **Windows → Mac**, auf **Add**.
2. Erlaube die **Eingabeüberwachung**: *Systemeinstellungen → Datenschutz & Sicherheit → Eingabeüberwachung → Tessellarium*. Das Modul versucht es selbst erneut, sobald der Zugriff erlaubt ist.
3. Fertig. Strg+C kopiert, Pos1 springt an den Zeilenanfang, Alt+Tab wechselt Apps.

| Vorlage | Was sie tut |
|---|---|
| **Windows → Mac** | Strg+C / V / X / Z / Y / A / S / F / N / O / P / T / W wirken wie ⌘, Pos1/Ende und Strg+Pos1/Ende wie am PC, Strg+←/→ springt wortweise, Strg+Rücktaste löscht ein Wort, Alt+Tab wechselt Apps, Alt+F4 schließt das Fenster, die Win-Taste allein öffnet Spotlight, Druck und Win+Shift+S machen Bildschirmfotos. Terminals und virtuelle Maschinen behalten die Mac-Belegung. |
| **Swap ⌃ and ⌘** | Control und Command tauschen überall die Plätze, auch beim Klicken. Der einfachste Weg, damit Strg wie am PC funktioniert. |
| **PC keyboard on a Mac** | Linke Alt- und Win-Taste tauschen die Plätze, sodass ⌘ wie auf einer Mac-Tastatur neben der Leertaste liegt. Rechtes Alt (AltGr) bleibt, Umlaute und Sonderzeichen tippst du wie bisher. |
| **Developer: text navigation** | Nur Textnavigation wie am PC: Pos1/Ende, Strg+Pos1/Ende, Strg+Pfeile und Strg+Rücktaste. ⌘-Kürzel bleiben wie am Mac. |

- **Eigene Belegungen.** Klicke auf **Custom remap**, nimm die gedrückte Taste oder das Kürzel auf und dann das, was gesendet werden soll, oder schalte die Taste ab. Eine Sondertaste kann allein angetippt etwas auslösen (⌘ allein öffnet Spotlight), und Sondertasten lassen sich nur auf einer Tastaturseite tauschen.
- **Ausnahmen pro App.** Jede Regelgruppe hat die Listen *Off in* und *Only in*. Gruppen weiter oben haben Vorrang.
- **Gut zu wissen.** In Passwortfeldern schaltet macOS die sichere Eingabe ein und verbirgt die Tastatur vor allen Apps, dort pausieren die Belegungen. Feststelltaste, fn/🌐 und Touch ID lassen sich nicht umbelegen. Regeln beziehen sich auf die physisch gedrückten Tasten.

### Updates

Einmal am Tag fragt Tessellarium anonym bei GitHub Releases nach einer neueren Version. Gibt es eine, erscheint ein Punkt am Menüleistensymbol, das Menü zeigt die Änderungen mit **Download** und **Skip this version**, und du bekommst eine macOS-Mitteilung pro Version. Nichts wird von selbst geladen oder installiert: **Download** öffnet die Release-Seite, und du ersetzt die App im Programme-Ordner. Einstellungen und Layouts bleiben erhalten. Die tägliche Prüfung und die Mitteilung schaltest du unter *Settings → General → Updates* ab, dort gibt es auch **Check now**.

### Installation

> Voraussetzungen: macOS 14 Sonoma oder neuer (Apple Silicon oder Intel).

Lade die neueste `Tessellarium-x.y.z.zip` unter [Releases](https://github.com/stelmach-systems/tessellarium/releases) herunter, entpacke sie und ziehe **Tessellarium.app** in den Programme-Ordner. Die App ist signiert, aber nicht von Apple notarisiert: Klicke sie beim ersten Mal mit der rechten Maustaste an und wähle **Öffnen** (oder Systemeinstellungen → Datenschutz & Sicherheit → **Dennoch öffnen**). Lieber selbst bauen? Das dauert zwei Minuten:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

Erlaube beim ersten Start den Zugriff auf **Bedienungshilfen**: *Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen → Tessellarium*. macOS verlangt das von jeder App, die Fenster anderer Apps bewegt.

### Tastenkürzel

Die Symbole sind Mac-Tastennamen. Das bedeuten sie und so heißt die Taste auf einer Windows-Tastatur (PC):

| Symbol | Mac-Taste | PC-Tastatur |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Mit der Vorlage *PC keyboard on a Mac* tauschen linke Alt- und Win-Taste die Plätze, dann ist ⌘ die Taste neben der Leertaste.

| Kürzel | Aktion |
|---|---|
| ⇧ Shift + ziehen | Zonen anzeigen und Fenster einrasten |
| ⇧ ⌘ + ziehen<br><sub>Shift + Command + ziehen · PC: Shift + Win + ziehen</sub> | Mehrere Zonen überspannen |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Fenster in die vorherige / nächste Zone (danach auf den nächsten Monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Fenster über die benachbarte Zone strecken |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Fenster in Zone 1–9 legen |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Ganzen Bildschirm füllen |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Layout-Editor öffnen |

Die Tasten für das Ziehen änderst du unter *Einstellungen → Zones*.

---

## Für Entwickler

### Architektur

<img src="../../docs/assets/modules.svg" alt="Architektur: Menüleisten-App, Modul-Registry mit gemeinsamen Diensten, Zones-Modul und künftige Module" width="100%">

Tessellarium ist eine native Menüleisten-App in **Swift 5.9, SwiftUI und AppKit**, gebaut als Swift Package. Sie ist als Suite angelegt: Jedes Werkzeug ist ein **Modul**, das an einen gemeinsamen Kern (Einstellungen, Berechtigungen, Tastenkürzel, UI-Kit) andockt.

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

**So funktioniert Keyboard Manager**

Ein aktiver `CGEventTap` auf HID-Ebene läuft in einem eigenen Thread, damit ein ausgelasteter Haupt-Thread nie das Tippen bremst. Jedes Tastenereignis durchläuft `RemapCore`, eine reine Zustandsmaschine mit Unit-Tests: Regeln beziehen sich auf die physisch gedrückten Tasten, eine umbelegte Taste wird mit `CGEvent(keyboardEventSource:)` neu erzeugt, damit ihre Zeichen zur neuen Taste passen, und der Tausch von Sondertasten ändert nur Ereignisse, die keine Regel übernommen hat. Regeln werden pro App im Vordergrund kompiliert, Ausnahmen pro App kosten beim Tippen also nichts. In Passwortfeldern aktiviert macOS Secure Input und verbirgt Tasten vor jedem Tap, dort pausiert die Umbelegung.

**So funktioniert Zones**

1. Ein reiner Lese-`CGEventTap` beobachtet Ziehbewegungen mit der linken Maustaste. Beim ersten Ereignis ermittelt er das Fenster unter dem Cursor (`AXUIElementCopyElementAtPosition`) und prüft, ob es wirklich bewegt wird, nicht skaliert und kein Text markiert wird.
2. Solange die Taste gehalten wird, wird der Cursor gegen zwischengespeicherte Zonen-Rechtecke geprüft; ein durchklickbares `NSPanel` zeichnet die Zonen mit `NSVisualEffectView`-Unschärfe.
3. Beim Loslassen wird das Fenster per `AXUIElementSetAttributeValue` skaliert und verschoben (Größe → Position → Größe, das funktioniert auch über Monitore hinweg).
4. Zonen werden als Anteile (0…1) der nutzbaren Bildschirmfläche gespeichert, damit ein Layout zu jeder Auflösung passt. Layouts werden pro Display-UUID zugeordnet.

**Ein Modul hinzufügen**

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

### Bauen, testen, Benchmark

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` signiert mit einer festen lokalen Identität, falls vorhanden, damit die Bedienungshilfen-Berechtigung Neubauten übersteht; sonst ad-hoc. Mit `SIGN_IDENTITY` wählst du eine Identität. `--bench` schickt 6 000 Ziehereignisse durch und gibt JSON aus.

### Leistung (Apple Silicon, Release-Build)

| Messgröße | Ergebnis |
|---|---|
| CPU im Leerlauf | 0 % (kein Polling nach erteilter Berechtigung) |
| Speicher im Leerlauf | ≈ 30 MB |
| Zonen-Treffertest pro Ziehereignis | ≈ 0,2 µs (ein 120-Hz-Frame sind 8 300 µs) |
| Gesamte Verarbeitung pro Ereignis | 0,003–0,03 ms |
| Neuzeichnen des Overlays bei Wechsel der Hervorhebung | ≈ 1 ms |
| Lecks im App-Code (`leaks --atExit`) | 0 |
| Tests | 71 Unit- und Performance-Tests |

### Datenschutz & Sicherheit

- Keine Analyse, keine Telemetrie. Einzige Netzwerkverbindung ist eine optionale, anonyme tägliche Abfrage der GitHub-Releases (in den Einstellungen abschaltbar).
- Einstellungen: `~/Library/Application Support/Tessellarium/settings.json`.
- Die Bedienungshilfen werden nur genutzt, um Position und Größe von Fenstern zu lesen und zu setzen.
- Keyboard Manager braucht die **Eingabeüberwachung**, um Tastendrücke zu sehen. Er ändert sie im Vorbeigehen und speichert, protokolliert oder sendet nie, was du tippst.

### Mitwirken

Issues und Pull Requests sind willkommen. Bitte vor einem Pull Request `swift test` ausführen.

---

## FAQ

**Wie rastet man Fenster auf dem Mac in eigene Zonen ein?**  
Installiere Tessellarium, erlaube die Bedienungshilfen und halte ⇧ Shift, während du ein Fenster ziehst. Layouts wählst oder gestaltest du im Editor (⌃⌥E = Control+Option+E).

**Gibt es eine FancyZones-Alternative für macOS?**  
Ja. Tessellarium bringt dieselbe Idee, eigene Zonen-Layouts mit Einrasten per Ziehen und überspannten Zonen, als native, kostenlose Open-Source-App auf den Mac.

**Wie teile ich einen 49-Zoll-Ultrawide in drei oder mehr Bereiche?**  
Wähle die Vorlage *Fokus Mitte* oder *3 / 4 Spalten* oder zeichne ein eigenes Layout und weise es in der Menüleiste dem Ultrawide zu.

**Was unterscheidet es von Rectangle, Magnet, Moom oder Loop?**  
Das sind tolle Werkzeuge, die vor allem auf feste Positionen wie Hälften und Drittel setzen. Tessellarium setzt auf deine eigenen Zonen-Layouts pro Monitor, mit visuellem Editor und Einrasten per Drag & Drop, was auf großen und Ultrawide-Bildschirmen am meisten zählt.

**Funktioniert es mit mehreren Monitoren?**  
Ja. Jeder Monitor hat sein eigenes Layout, und ⌃⌥←/→ (Control+Option+←/→) schiebt ein Fenster nach der letzten Zone auf den nächsten Monitor.

**Sammelt es Daten?**  
Nein. Es sendet nur eine anonyme tägliche Anfrage an GitHub nach der neuesten Versionsnummer, und die lässt sich abschalten.

**Wie nutze ich Windows-Tastenkürzel auf dem Mac?**  
Füge in Keyboard Manager die Vorlage *Windows → Mac* hinzu. Strg+C/V/X/Z, Pos1/Ende, Strg+Pfeile, Alt+Tab und Alt+F4 funktionieren dann wie unter Windows, Terminals und virtuelle Maschinen behalten die Mac-Belegung.

**Gibt es eine einfachere, kostenlose Alternative zu Karabiner-Elements?**  
Für das alltägliche Umbelegen ja. Keyboard Manager bietet fertige Vorlagen, eine Aufnahme für eigene Belegungen und Ausnahmen pro App in einem normalen Einstellungsfenster, ohne Konfigurationsdateien und ohne Systemtreiber. Für sehr komplexe Regeln bleibt Karabiner-Elements das Werkzeug der Wahl.

**Kann ich eine PC-Tastatur am Mac verwenden?**  
Ja. Die Vorlage *PC keyboard on a Mac* tauscht die linke Alt- und Win-Taste, damit ⌘ neben der Leertaste liegt, und rechtes Alt (AltGr) tippt weiter Sonderzeichen.

**Zeichnet Keyboard Manager auf, was ich tippe?**  
Nein. Er ändert Tastenereignisse im Vorbeigehen und speichert oder sendet sie nie. macOS fragt nach der Eingabeüberwachung, weil jede App zum Umbelegen Tastendrücke sehen muss.

**Wie aktualisiere ich Tessellarium?**  
Die App prüft einmal am Tag GitHub und zeigt einen Punkt am Menüleistensymbol, wenn eine neue Version da ist. Klicke auf **Download** und ersetze die App im Programme-Ordner. Einstellungen und Layouts bleiben. Alle Änderungen stehen im [Changelog](../../CHANGELOG.md).

---

## Lizenz

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium ist ein unabhängiges Projekt. Es ist von zonenbasierten Fenstermanagern wie Microsoft PowerToys FancyZones inspiriert, steht aber in keiner Verbindung zu Microsoft und wird von Microsoft weder unterstützt noch gesponsert. PowerToys und FancyZones sind Marken der Microsoft Corporation. macOS ist eine Marke von Apple Inc.*
