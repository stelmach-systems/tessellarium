<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: kostenlose Tools im Stil von PowerToys für macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Kostenlose Tools im Stil von PowerToys für macOS: Fensterzonen für große und Ultrawide-Monitore, Windows-Kürzel auf dem Mac, Maus-Helfer, Fenster, die oben bleiben, Stapel-Umbenennen von Dateien und App-Arbeitsbereiche.**

Kostenlos & Open Source · natives Swift · Menüleisten-App · kein Tracking

[English](../../README.md) · [Polski](README.pl.md) · **Deutsch** · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Für alle](#für-alle) · [Für Entwickler](#für-entwickler) · [FAQ](#faq)

**Neu in 1.5.0:** 🗂️ Workspaces: Speichere die Apps, mit denen du arbeitest, samt Fensterplätzen und öffne das ganze Set mit Ctrl + Option + Shift + 1…9 in seinen Zonen. Damit sind alle sechs geplanten Tools da. [Versionshinweise](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Changelog](../../CHANGELOG.md)

</div>

---

## Für alle

### Was ist Tessellarium?

Tessellarium ist eine kostenlose Open-Source-App für die Menüleiste, die **Tools im Stil von PowerToys auf den Mac** bringt. Statt für jede Kleinigkeit eine eigene App zu installieren, bekommst du eine App mit mehreren Werkzeugen (Modulen) und schaltest nur die ein, die du brauchst: Fenster in Zonen anordnen, Windows-Tastenkürzel nutzen, den Mauszeiger finden, ein Fenster im Vordergrund halten, viele Dateien auf einmal umbenennen und mit einem Kürzel ein ganzes Set von Apps öffnen, jede an ihrem Platz.

<img src="../../docs/assets/suite.svg" alt="Tessellarium-Module: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename und Workspaces" width="100%">

| | Modul | Was es tut | Ausprobieren |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Teilt jeden Monitor, besonders einen Ultrawide, in eigene Zonen und rastet Fenster darin ein. | Fenster mit gedrückter **Umschalttaste** ziehen |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Belegt Tasten und Kürzel neu. Die Vorlage **Windows → Mac** lässt Strg+C, Strg+V, Alt+Tab und Pos1/Ende wie am PC funktionieren. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Findet den Zeiger auf großen Bildschirmen, hebt Klicks hervor, zeigt ein Fadenkreuz. | Zweimal **Strg** drücken |
| 📌 | **[Always On Top](#always-on-top)** | Hält ein Fenster über den anderen oder lässt eine Live-Vorschau als Bild-in-Bild schweben. | Fenster anklicken, dann **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Benennt viele Dateien auf einmal um: Suchen und Ersetzen, reguläre Ausdrücke, Nummerierung, Groß-/Kleinschreibung, mit Live-Vorschau und Rückgängig. | Dateien im Finder auswählen, dann **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Speichert ein Set von Apps und ihre Fensterplätze und öffnet sie mit einem Kürzel wieder in ihren Zonen. | Menü → **Save current windows as a workspace**, dann **Ctrl + Option + Shift + 1** |

### Eine App, viele Werkzeuge

- 🧰 **Wähle deine Werkzeuge.** Jedes Modul lässt sich in den Einstellungen ein- und ausschalten, alle sitzen unter einem Menüleistensymbol.
- 🔒 **Privat.** Sammelt nichts, braucht kein Konto, speichert die Einstellungen in einer lokalen Datei.
- 🌍 **Oberfläche auf Englisch und Polnisch**, passend zur macOS-Sprache (in den Einstellungen änderbar).
- 🔔 **Update-Hinweise.** Einmal am Tag prüft die App die GitHub-Releases; gibt es eine neue Version, erscheinen eine macOS-Mitteilung und ein Hinweis im Menü. Nichts wird automatisch installiert, und in den Einstellungen lässt es sich abschalten.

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

### Zones

macOS kann ein Fenster auf die linke oder rechte Bildschirmhälfte legen. Auf einem großen oder Ultrawide-Monitor reicht das nicht: Du willst drei, vier oder fünf Bereiche, einen breiten in der Mitte und schmale an den Seiten. Mit Tessellarium zeichnest du diese Bereiche (**Zonen**) einmal und legst Fenster dann sofort hinein.

<img src="../../docs/assets/how-it-works.svg" alt="Shift beim Ziehen eines Fensters halten: Glas-Zonen erscheinen und das Fenster rastet in der hervorgehobenen Zone ein" width="100%">

- 🪟 **Einrasten per Ziehen.** Halte **⇧ Shift**, während du ein Fenster an der Titelleiste ziehst. Die Zonen erscheinen; lass los, und das Fenster füllt die Zone.
- 🧩 **Mehrere Zonen überspannen.** Halte zusätzlich **⌘ Command** und fahre über mehrere Zonen, oder lass das Fenster in der Lücke zwischen zwei Zonen fallen.
- ⌨️ **Per Tastatur.** Fenster verschieben, strecken und maximieren, ohne die Maus zu berühren.
- 🎨 **Eigene Layouts.** Spalten, Zeilen, Raster, ein breiter Fokusbereich oder eine völlig freie Leinwand. Zonen verschieben und skalieren; Kanten rasten aneinander ein.
- 🖥️ **Ein Layout pro Monitor.** Der Ultrawide bekommt drei Spalten, der Laptop zwei Hälften. Umschalten mit einem Klick in der Menüleiste.

<img src="../../docs/assets/layouts.svg" alt="Integrierte Vorlagen: Fokus Mitte, drei Spalten, Mitte mit geteilten Seiten, vier Spalten, Raster" width="100%">

### Keyboard Manager

Keyboard Manager ändert, was Tasten und Kürzel tun, in allen Apps oder nur in ausgewählten. Er ist für alle gedacht, die täglich zwischen Windows und Mac wechseln oder eine PC-Tastatur am Mac nutzen.

**In drei Schritten startklar**

1. Öffne *Settings → Keyboard Manager* und klicke bei einer Vorlage, etwa **Windows → Mac**, auf **Add**.
2. Erlaube die **Eingabeüberwachung**: *Systemeinstellungen → Datenschutz & Sicherheit → Eingabeüberwachung → Tessellarium*. Das Modul versucht es selbst erneut, sobald der Zugriff erlaubt ist.
3. Fertig. Strg+C kopiert, Pos1 springt an den Zeilenanfang, Alt+Tab wechselt Apps.

| Vorlage | Was sie tut |
|---|---|
| **Windows → Mac** | **Strg + jeder Buchstabe, jede Ziffer und jedes Satzzeichen** wirkt wie ⌘ Cmd, mit oder ohne Umschalt: Strg+C/V/X/Z, Strg+A/S/F, Strg+R neu laden, Strg+L Adressleiste, Strg+T/W Tabs, Strg+Umschalt+T Tab wiederherstellen, Strg+Umschalt+N privates Fenster und so weiter. Zwei Ausnahmen: Strg+H und Strg+Q, denn ⌘H blendet aus und ⌘Q beendet eine App. Strg+Y wiederholt. Kürzel mit Strg + Option (etwa die von Zones) bleiben unberührt. Pos1/Ende und Strg+Pos1/Ende wie am PC, Strg+←/→ springt wortweise, Strg+Rücktaste löscht ein Wort, Alt+Tab wechselt Apps, Alt+F4 schließt das Fenster, die Win-Taste allein öffnet Spotlight, Druck und Win+Shift+S machen Bildschirmfotos. Terminals und virtuelle Maschinen behalten die Mac-Belegung. Früher hinzugefügte Gruppen bekommen die neue Strg-Regel automatisch. |
| **Swap ⌃ and ⌘** | Control und Command tauschen überall die Plätze, auch beim Klicken. Der einfachste Weg, damit Strg wie am PC funktioniert. |
| **PC keyboard on a Mac** | Linke Alt- und Win-Taste tauschen die Plätze, sodass ⌘ wie auf einer Mac-Tastatur neben der Leertaste liegt. Rechtes Alt (AltGr) bleibt, Umlaute und Sonderzeichen tippst du wie bisher. |
| **Developer: text navigation** | Nur Textnavigation wie am PC: Pos1/Ende, Strg+Pos1/Ende, Strg+Pfeile und Strg+Rücktaste. ⌘-Kürzel bleiben wie am Mac. |

- **Eigene Belegungen.** Klicke auf **Custom remap**, nimm die gedrückte Taste oder das Kürzel auf und dann das, was gesendet werden soll, oder schalte die Taste ab. Eine Sondertaste kann allein angetippt etwas auslösen (⌘ allein öffnet Spotlight), und Sondertasten lassen sich nur auf einer Tastaturseite tauschen.
- **Ausnahmen pro App.** Jede Regelgruppe hat die Listen *Off in* und *Only in*. Gruppen weiter oben haben Vorrang.
- **Gut zu wissen.** In Passwortfeldern schaltet macOS die sichere Eingabe ein und verbirgt die Tastatur vor allen Apps, dort pausieren die Belegungen. Feststelltaste, fn/🌐 und Touch ID lassen sich nicht umbelegen. Regeln beziehen sich auf die physisch gedrückten Tasten.

### Mouse Utilities

Drei kleine Helfer für große und mehrere Monitore, Präsentationen und Bildschirmaufnahmen. Einschalten und anpassen unter *Settings → Mouse Utilities*; Hervorhebung und Fadenkreuz haben außerdem Schalter im Menüleisten-Menü.

| Werkzeug | Was es tut | So startest du es |
|---|---|---|
| 🔦 **Find my mouse** | Dunkelt den Bildschirm ab und lässt einen hellen Kreis um den Zeiger. Verschwindet bei einem Klick, einem Tastendruck oder nach 3 Sekunden ohne Bewegung. Kreisgröße und Abdunklung sind einstellbar. | Zweimal **Strg** drücken, die Maus schütteln oder **Ctrl + Option + Shift + F** (PC-Tastatur: Strg + Alt + Umschalt + F). Auswahl in den Einstellungen. |
| 🟡 **Click highlighter** | Ein farbiger Ring bei jedem Klick: gelb für die linke, pink für die rechte Taste. Farben und Größe sind einstellbar. | **Ctrl + Option + Shift + H** (PC-Tastatur: Strg + Alt + Umschalt + H) schaltet ein und aus. |
| ➕ **Crosshairs** | Linien über alle Bildschirme, die sich am Zeiger treffen. Farbe, Stärke, Deckkraft und Abstand um den Zeiger sind einstellbar. | **Ctrl + Option + Shift + P** (PC-Tastatur: Strg + Alt + Umschalt + P) schaltet ein und aus. |

Find my mouse ist von Anfang an aktiv (zweimal Strg); Hervorhebung und Fadenkreuz starten ausgeschaltet. Die Effekte lassen Klicks durch, existieren nur, solange sie sichtbar sind, und brauchen keine Berechtigung außer den Bedienungshilfen.

### Always On Top

Behalte ein Fenster im Blick, während du in anderen arbeitest: Videocall, Chat, Notizen, Build-Log oder ein Video. macOS bietet Apps keinen öffentlichen Weg, das Fenster einer anderen App festzupinnen, deshalb hat Tessellarium zwei Modi.

| Modus | Was er tut | Kürzel |
|---|---|---|
| 📌 **On top** | Das echte Fenster bleibt voll bedienbar. Sobald ein anderes Fenster nach vorne kommt, holt Tessellarium das fixierte wieder nach oben (für einen Sekundenbruchteil kann es verdeckt sein). Ein farbiger Rahmen markiert es. | Fenster anklicken, dann **Ctrl + Option + T** (PC-Tastatur: Strg + Alt + T). Dasselbe Kürzel löst es wieder. |
| 🖼️ **Live preview** | Eine schwebende Live-Kopie des Fensters zum Ansehen (Bild-in-Bild) über allem, sogar über Vollbild-Apps. Erscheint oben rechts; ziehen zum Verschieben, Größe mit festem Seitenverhältnis, Schließen-Knopf beim Überfahren, Doppelklick springt zum Original. | Fenster anklicken, dann **Ctrl + Option + Shift + T** (PC-Tastatur: Strg + Alt + Umschalt + T). |

- Du kannst mehrere Fenster fixieren. Sie stehen im Menüleisten-Menü mit einem Knopf zum Lösen, geschlossene Fenster verschwinden von selbst. Das andere Kürzel auf einem fixierten Fenster wechselt den Modus.
- Solange du eine Maustaste hältst, wird nichts nach oben geholt, Ziehen und Markieren werden also nie unterbrochen.
- *Settings → Always On Top*: Rahmen ein oder aus, Farbe (standardmäßig Violett) und Stärke, Deckkraft der Vorschau, Kürzel ein oder aus.
- **Live preview** braucht die Berechtigung **Bildschirmaufnahme**, die beim ersten Mal abgefragt wird: *Systemeinstellungen → Datenschutz & Sicherheit → Bildschirm- und Systemaudioaufnahme → Tessellarium*. **On top** braucht nur die Bedienungshilfen.

### PowerRename

Benenne Dutzende oder Hunderte Dateien in einem Rutsch um, etwa Urlaubsfotos, Rechnungen oder Exporte, und sieh jeden neuen Namen, bevor sich etwas ändert.

**Drei Wege zum Start**

1. Dateien im Finder auswählen und **Ctrl + Option + R** drücken (PC-Tastatur: Strg + Alt + R). Beim ersten Mal fragt macOS, ob Tessellarium den Finder steuern darf (es liest nur, welche Dateien ausgewählt sind).
2. Im Finder Rechtsklick → **Dienste** (oder **Schnellaktionen**) → **Rename with Tessellarium**.
3. Im Tessellarium-Menü → **Rename files…**, dann Dateien ins Fenster ziehen oder **Add files…** klicken.

| Option | Was sie tut |
|---|---|
| **Search for / Replace with** | Standardmäßig einfacher Text. Mit **Regular expressions** gehen Muster und Gruppen (`$1`, `$2`). **Match case** und **All occurrences** sind Schalter. |
| **{n}** | `{n}` in *Replace with* (z. B. `Foto {n}`) nummeriert die Dateien. Start, Schrittweite und Stellen (001, 002…) sind wählbar. |
| **Apply to** | Name only, Extension only oder Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case oder Sentence case. |
| **Files / Folders** | Ob Dateien, Ordner oder beides umbenannt werden. |

- **Live-Vorschau.** Jede Zeile zeigt den aktuellen und den neuen Namen. Namen, die kollidieren würden oder die macOS nicht annimmt, werden markiert und übersprungen, es wird also nie etwas überschrieben.
- **Sicheres Umbenennen und Rückgängig.** Jede Datei bekommt erst einen temporären, dann den endgültigen Namen, daher klappen Tausch (a → b, b → a) und reine Groß-/Kleinschreibung (foto.JPG → foto.jpg). **Undo** stellt die letzte Umbenennung wieder her.

### Workspaces

Speichere die Apps für eine Art von Arbeit, zum Beispiel Editor, Browser und Chat, zusammen mit Monitor und Zone jedes Fensters. Später startet ein Kürzel die fehlenden Apps und legt jedes Fenster zurück an seinen Platz.

**So geht's**

1. Ordne deine Fenster so an, wie du sie magst, am besten in Zonen.
2. Klicke im Tessellarium-Menü auf **Save current windows as a workspace** (oder **Save current windows** in *Settings → Workspaces*). Für jede sichtbare App merkt sich Tessellarium ihr vorderstes Fenster: Monitor, die belegte(n) Zone(n) (oder die Position, wenn es in keiner Zone liegt) und das Zonen-Layout jedes Monitors.
3. Drücke später **Ctrl + Option + Shift + 1…9** (PC-Tastatur: Strg + Alt + Umschalt + 1…9) oder wähle den Arbeitsbereich im Menü. Nicht laufende Apps starten, ausgeblendete und minimierte Fenster kommen zurück, und jedes Fenster wandert in seine Zone.

- **Bearbeiten in *Settings → Workspaces*:** umbenennen, nach oben oder unten schieben (der Platz in der Liste ist die Nummer 1…9), **Add app…**, den Platz jeder App wählen (eine Zone, **Custom position** oder **Where the app opens it**), **Replace with current windows** oder löschen.
- **Optionen je Arbeitsbereich:** **Set zone layouts** stellt auch jeden Monitor auf das gespeicherte Zonen-Layout um; **Hide other apps** blendet alle Apps aus, die nicht dazugehören.
- **Andere Monitore?** Fehlt ein gespeicherter Monitor, landen seine Fenster auf dem Monitor an derselben Stelle von links nach rechts. Die Kürzel lassen sich in *Settings → Workspaces* abschalten.

### Updates

Einmal am Tag fragt Tessellarium anonym bei GitHub Releases nach einer neueren Version. Gibt es eine, erscheint ein Punkt am Menüleistensymbol, das Menü zeigt die Änderungen mit **Download** und **Skip this version**, und du bekommst eine macOS-Mitteilung pro Version. Nichts wird von selbst geladen oder installiert: **Download** öffnet die Release-Seite, und du ersetzt die App im Programme-Ordner. Einstellungen und Layouts bleiben erhalten. Die tägliche Prüfung und die Mitteilung schaltest du unter *Settings → General → Updates* ab, dort gibt es auch **Check now**.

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

In der App wählst du, wie Kürzel geschrieben werden: *Settings → General → Show keys as* → **Mac-Namen** (Ctrl + Option + Shift + H, Standard), **Windows-Namen** (Ctrl + Alt + Shift + H) oder **Mac-Symbole** (⌃⌥⇧H).

| Kürzel | Aktion |
|---|---|
| ⇧ Shift + ziehen | Zonen anzeigen und Fenster einrasten |
| ⇧ ⌘ + ziehen<br><sub>Shift + Command + ziehen · PC: Shift + Win + ziehen</sub> | Mehrere Zonen überspannen |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Fenster in die vorherige / nächste Zone (danach auf den nächsten Monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Fenster über die benachbarte Zone strecken |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Fenster in Zone 1–9 legen |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Ganzen Bildschirm füllen |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Layout-Editor öffnen |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Maus finden (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Klick-Hervorhebung ein / aus |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Fadenkreuz ein / aus |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Angeklicktes Fenster oben fixieren / lösen (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Live-Vorschau des Fensters über allem |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Im Finder ausgewählte Dateien umbenennen (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Arbeitsbereich 1…9 öffnen (Workspaces) |

Die Tasten für das Ziehen änderst du unter *Einstellungen → Zones*.

---

## Für Entwickler

### Architektur

<img src="../../docs/assets/modules.svg" alt="Architektur: Menüleisten-App, Modul-Registry mit gemeinsamen Diensten, Module Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename und Workspaces sowie künftige Module" width="100%">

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

**So funktioniert Keyboard Manager**

Ein aktiver `CGEventTap` auf HID-Ebene läuft in einem eigenen Thread, damit ein ausgelasteter Haupt-Thread nie das Tippen bremst. Jedes Tastenereignis durchläuft `RemapCore`, eine reine Zustandsmaschine mit Unit-Tests: Regeln beziehen sich auf die physisch gedrückten Tasten, eine umbelegte Taste wird mit `CGEvent(keyboardEventSource:)` neu erzeugt, damit ihre Zeichen zur neuen Taste passen, und der Tausch von Sondertasten ändert nur Ereignisse, die keine Regel übernommen hat. Regeln werden pro App im Vordergrund kompiliert, Ausnahmen pro App kosten beim Tippen also nichts. In Passwortfeldern aktiviert macOS Secure Input und verbirgt Tasten vor jedem Tap, dort pausiert die Umbelegung.

**So funktioniert Mouse Utilities**

`NSEvent`-Monitore beobachten Maus und Sondertasten nur, solange ein Werkzeug sie braucht. Die reine, unit-getestete `MouseLogic` erkennt doppeltes Strg und Schütteln der Maus und berechnet die Linien des Fadenkreuzes. Jeder Effekt ist ein randloses, klickdurchlässiges `NSPanel` (`ignoresMouseEvents`) pro Bildschirm, das nur existiert, solange es sichtbar ist; im Leerlauf wird nichts gezeichnet.

**So funktioniert Always On Top**

macOS bietet Apps keine öffentliche API, um die Ebene fremder Fenster zu ändern. **On top** hebt das echte Fenster daher per `AXRaise` wieder an, sobald eine andere App aktiv wird oder ein Fenster nach vorne kommt, dazu eine Sicherheitsprüfung pro Sekunde, und pausiert, solange eine Maustaste gedrückt ist. Der Rahmen ist ein klickdurchlässiges `NSPanel` direkt über dem Fenster. **Live preview** streamt das einzelne Fenster mit ScreenCaptureKit (`SCStream`, 30 fps) in ein randloses schwebendes Panel, das auf jedem Space erscheint, auch im Vollbild. Fixierungen werden über die `CGWindowID` zugeordnet, geschlossene Fenster fallen automatisch weg.

**So funktioniert PowerRename**

Die reine, unit-getestete `RenameEngine` berechnet jeden neuen Namen (Suchen und Ersetzen oder `NSRegularExpression`, `{n}`-Zähler, Schreibweise, Trennung von Name und Endung) und prüft Kollisionen pro Ordner. Das Umbenennen läuft in zwei Phasen: Jedes Element bekommt erst einen versteckten temporären Namen, dann den endgültigen, tiefste Pfade zuerst, damit das Umbenennen eines Ordners keine Pfade darin zerstört; bei einem Fehler wird es zurückbenannt. Die Finder-Auswahl kommt über ein kleines Apple Event (Berechtigung Automation), der Dienst ist in der `Info.plist` (`NSServices`) deklariert.

**So funktioniert Workspaces**

Beim Speichern liest Tessellarium über die Accessibility-API das vorderste Standardfenster jeder laufenden App und macht aus seinem Rahmen eine Platzierung: die Zonen des aktuellen Zones-Layouts, die es belegt, oder eine Position relativ zum sichtbaren Bildschirmbereich. Der reine, unit-getestete `WorkspacePlanner` übernimmt dieses Zuordnen und wählt den Zielmonitor (gespeicherte ID, sonst derselbe Index von links nach rechts, sonst der erste). `WorkspaceRunner` startet fehlende Apps mit `NSWorkspace`, blendet sie ein, wartet bis zu 10 Sekunden auf ein Fenster, holt es aus dem Dock zurück und setzt seinen Rahmen per `AXUIElement`, genau wie Zones ein Fenster einrastet. Arbeitsbereiche liegen in derselben Einstellungs-JSON wie alles andere.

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
| Tests | 115 Unit- und Performance-Tests |

### Datenschutz & Sicherheit

- Keine Analyse, keine Telemetrie. Einzige Netzwerkverbindung ist eine optionale, anonyme tägliche Abfrage der GitHub-Releases (in den Einstellungen abschaltbar).
- Einstellungen: `~/Library/Application Support/Tessellarium/settings.json`.
- Die Bedienungshilfen werden nur genutzt, um Position und Größe von Fenstern zu lesen und zu setzen.
- Keyboard Manager braucht die **Eingabeüberwachung**, um Tastendrücke zu sehen. Er ändert sie im Vorbeigehen und speichert, protokolliert oder sendet nie, was du tippst.
- Mouse Utilities braucht keine zusätzliche Berechtigung. Die Effekte lassen Klicks durch, erscheinen nur auf deinem Bildschirm und zeichnen nichts auf.
- Always On Top: Die Live-Vorschau nutzt die Bildschirmaufnahme nur, um das eine gewählte Fenster auf deinem Bildschirm zu zeigen. Nichts wird gespeichert oder gesendet. Der Modus **On top** braucht nur die Bedienungshilfen.
- PowerRename benennt nur Dateien um, die du hinzufügst, und zeigt jeden neuen Namen vorher an. Um die Finder-Auswahl zu lesen, fragt es einmal nach der Berechtigung **Automation** für den Finder (*Systemeinstellungen → Datenschutz & Sicherheit → Automation*).
- Workspaces nutzt dieselbe Bedienungshilfen-Berechtigung wie Zones. Ein Arbeitsbereich speichert nur App-IDs, Namen, Monitor-IDs und Fensterpositionen, in deiner lokalen Einstellungsdatei.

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

**Wie finde ich den Mauszeiger auf einem großen oder Ultrawide-Monitor?**  
Drücke zweimal Strg. Mouse Utilities dunkelt den Bildschirm ab und zeigt einen hellen Kreis um den Zeiger. Du kannst auch die Maus schütteln oder Ctrl + Option + Shift + F drücken (PC-Tastatur: Strg + Alt + Umschalt + F).

**Wie hebe ich Mausklicks für Bildschirmaufnahmen oder Präsentationen auf dem Mac hervor?**  
Schalte die Klick-Hervorhebung mit Ctrl + Option + Shift + H oder im Menü ein. Jeder Klick zeigt einen farbigen Ring: gelb für links, pink für rechts.

**Kann die App Kürzel mit Windows-Tastennamen anzeigen?**  
Ja. Wähle unter *Settings → General → Show keys as* Windows-Namen (Ctrl, Alt, Win), Mac-Namen (Ctrl, Option, Cmd) oder Mac-Symbole (⌃ ⌥ ⌘).

**Wie halte ich ein Fenster auf dem Mac immer im Vordergrund?**  
Klicke das Fenster an und drücke Ctrl + Option + T (PC-Tastatur: Strg + Alt + T). Always On Top holt es wieder über die anderen Fenster, sobald etwas es verdeckt, und markiert es mit einem farbigen Rahmen. Dasselbe Kürzel löst es.

**Gibt es Bild-in-Bild für jedes Fenster unter macOS?**  
Ja. Drücke auf einem Fenster Ctrl + Option + Shift + T, und eine Live-Vorschau schwebt über allem, sogar über Vollbild-Apps. Sie ist nur zum Ansehen; ein Doppelklick führt zum Original. Dafür ist die Berechtigung Bildschirmaufnahme nötig.

**Wie benenne ich auf dem Mac mehrere Dateien auf einmal um?**  
Wähle die Dateien im Finder aus und drücke Ctrl + Option + R (PC-Tastatur: Strg + Alt + R). PowerRename öffnet sich mit diesen Dateien; gib ein, was gesucht und wodurch es ersetzt werden soll, prüfe die Vorschau und klicke auf **Rename**. **Undo** stellt die alten Namen wieder her.

**Gibt es PowerRename für macOS mit regulären Ausdrücken und Nummerierung?**  
Ja. PowerRename in Tessellarium kann reguläre Ausdrücke mit Gruppen ($1, $2), `{n}`-Nummerierung mit Start, Schrittweite und Stellen, Groß-/Kleinschreibung sowie nur Name oder nur Endung ändern, mit Live-Vorschau, die Kollisionen überspringt.

**Wie öffne ich auf dem Mac ein Set von Apps mit einem Kürzel?**  
Ordne die Fenster an und klicke im Tessellarium-Menü auf **Save current windows as a workspace**. Mit Ctrl + Option + Shift + 1 (PC-Tastatur: Strg + Alt + Umschalt + 1) öffnest du den ersten Arbeitsbereich: Fehlende Apps starten, und jedes Fenster kehrt in seine Zone zurück.

**Gibt es PowerToys Workspaces für macOS?**  
Ja. Das Workspaces-Modul von Tessellarium speichert Apps zusammen mit Monitor und Zone und stellt sie mit einem Kürzel wieder her (bis zu neun Arbeitsbereiche). Es arbeitet mit Zones-Layouts zusammen und kommt auch damit klar, wenn ein Monitor fehlt.

---

## Lizenz

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium ist ein unabhängiges Projekt. Es ist von zonenbasierten Fenstermanagern wie Microsoft PowerToys FancyZones inspiriert, steht aber in keiner Verbindung zu Microsoft und wird von Microsoft weder unterstützt noch gesponsert. PowerToys und FancyZones sind Marken der Microsoft Corporation. macOS ist eine Marke von Apple Inc.*
