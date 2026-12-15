<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: własne strefy okien na macOS" width="100%">

# Tessellarium

**Własne strefy okien na macOS. Podziel dowolny monitor, zwłaszcza 49-calowy ultrawide, na swój układ i wrzucaj do niego okna jednym przeciągnięciem albo skrótem.**

Darmowa i open source · natywny Swift · aplikacja w pasku menu · bez śledzenia

[English](../../README.md) · **Polski** · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Dla każdego](#dla-każdego) · [Dla programistów](#dla-programistów) · [FAQ](#faq)

**Nowość w 1.1.0:** ⌨️ Keyboard Manager, przemapowanie klawiszy i skrótów z gotowym szablonem **Windows → Mac**. [Informacje o wydaniu](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Lista zmian](../../CHANGELOG.md)

</div>

---

## Dla każdego

### Czym jest Tessellarium?

macOS potrafi ustawić okno na lewej albo prawej połowie ekranu. Na dużym lub ultraszerokim monitorze to za mało: chcesz trzech, czterech albo pięciu obszarów, szerokiego pośrodku i węższych po bokach. Tessellarium pozwala raz narysować takie obszary (**strefy**), a potem błyskawicznie wrzucać do nich okna.

<img src="../../docs/assets/how-it-works.svg" alt="Przytrzymaj Shift podczas przeciągania okna: pojawiają się szklane strefy, a okno wskakuje do podświetlonej" width="100%">

### Co potrafi

- 🪟 **Przyciąganie przeciągnięciem.** Przytrzymaj **⇧ Shift** i przeciągnij okno za pasek tytułu. Pojawią się strefy; puść okno nad jedną z nich, a wypełni ją.
- 🧩 **Kilka stref naraz.** Przytrzymaj dodatkowo **⌘ Command** i przejedź przez strefy albo upuść okno w przerwie między dwiema strefami.
- ⌨️ **Klawiatura.** Przenoś, rozciągaj i powiększaj okna bez dotykania myszy.
- 🎨 **Własne układy.** Kolumny, wiersze, siatki, szeroki obszar fokusu albo zupełnie wolny canvas. Przesuwaj strefy i zmieniaj ich rozmiar; krawędzie przyciągają się do siebie.
- 🖥️ **Osobny układ dla każdego monitora.** Ultrawide dostaje trzy kolumny, ekran laptopa dwie połówki. Zmiana jednym kliknięciem w pasku menu.
- ⌨️ **Keyboard Manager.** Przemapuj dowolny klawisz lub skrót, wszędzie albo tylko w wybranych aplikacjach. Gotowe szablony: **Windows → Mac** (Ctrl+C/V/X/Z, Home/End, Ctrl+strzałki, Alt+Tab, Alt+F4, klawisz Win otwierający Spotlight), zamiana Ctrl ↔ ⌘, klawiatura PC przy Macu oraz nawigacja w tekście dla programistów. Terminale i maszyny wirtualne zostają po macowemu.
- 🔒 **Prywatność.** Niczego nie zbiera, nie wymaga konta, ustawienia trzyma w jednym lokalnym pliku.
- 🌍 **Interfejs po angielsku i po polsku**, zgodnie z językiem macOS (do zmiany w Ustawieniach).
- 🔔 **Powiadomienia o nowych wersjach.** Raz dziennie aplikacja sprawdza wydania na GitHubie; gdy pojawi się nowa wersja, dostajesz powiadomienie macOS i baner w menu. Nic nie instaluje się samo, a w Ustawieniach można to wyłączyć.

<img src="../../docs/assets/layouts.svg" alt="Wbudowane szablony: fokus w centrum, trzy kolumny, centrum z bokami, cztery kolumny, siatka" width="100%">

### Instalacja

> Wymagania: macOS 14 Sonoma lub nowszy (Apple silicon albo Intel).

Pobierz najnowszy plik `Tessellarium-x.y.z.zip` z [Releases](https://github.com/stelmach-systems/tessellarium/releases), rozpakuj go i przeciągnij **Tessellarium.app** do Aplikacji. Aplikacja jest podpisana, ale nie notaryzowana przez Apple, więc za pierwszym razem kliknij ją prawym przyciskiem i wybierz **Otwórz** (albo Ustawienia systemowe → Prywatność i ochrona → **Otwórz mimo to**). Wolisz zbudować ją sam? To dwie minuty:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

Przy pierwszym uruchomieniu zezwól na **Dostępność**: *Ustawienia systemowe → Prywatność i ochrona → Dostępność → Tessellarium*. macOS wymaga tego od każdej aplikacji, która przesuwa okna innych programów.

### Skróty klawiszowe

| Skrót | Działanie |
|---|---|
| ⇧ + przeciągnij | Pokaż strefy i przyciągnij okno |
| ⇧ ⌘ + przeciągnij | Rozciągnij okno na kilka stref |
| ⌃ ⌥ ← / → | Przenieś okno do poprzedniej / następnej strefy (dalej na kolejny monitor) |
| ⌃ ⌥ ⇧ ← / → | Rozciągnij okno na sąsiednią strefę |
| ⌃ ⌥ 1 … 9 | Wrzuć okno do strefy 1–9 |
| ⌃ ⌥ ↩ | Wypełnij cały ekran |
| ⌃ ⌥ E | Otwórz edytor układów |

Klawisze przeciągania zmienisz w *Ustawienia → Zones*.

---

## Dla programistów

### Architektura

<img src="../../docs/assets/modules.svg" alt="Architektura: aplikacja w pasku menu, rejestr modułów ze wspólnymi usługami, moduł Zones i kolejne moduły" width="100%">

Tessellarium to natywna aplikacja w pasku menu napisana w **Swift 5.9, SwiftUI i AppKit**, zbudowana jako pakiet Swift. Jest pomyślana jako zestaw narzędzi: każde narzędzie to **moduł** podłączany do wspólnego rdzenia (ustawienia, uprawnienia, skróty, zestaw UI).

```
Sources/Tessellarium
├── App/            AppDelegate, status item, popover, windows
├── Core/           TessellariumModule + ModuleRegistry, SettingsStore (JSON),
│                   Permissions, HotKeyCenter (Carbon), AX (Accessibility API),
│                   ScreenGeometry, UpdateChecker (GitHub Releases), Benchmark
├── UI/             glass design kit, menu bar popover, settings
└── Modules/Zones/  models, templates, geometry, DragMonitor (CGEventTap),
                    overlay, layout editor, settings
```

**Jak działa Zones**

1. `CGEventTap` w trybie tylko do odczytu obserwuje przeciąganie lewym przyciskiem. Przy pierwszym zdarzeniu znajduje okno pod kursorem (`AXUIElementCopyElementAtPosition`) i sprawdza, czy okno naprawdę się przesuwa, a nie zmienia rozmiaru ani nie zaznacza tekstu.
2. Gdy klawisz jest wciśnięty, pozycja kursora jest sprawdzana względem zapamiętanych prostokątów stref; przezroczysty `NSPanel` rysuje strefy z rozmyciem `NSVisualEffectView`.
3. Po puszczeniu przycisku okno dostaje nowy rozmiar i pozycję przez `AXUIElementSetAttributeValue` (rozmiar → pozycja → rozmiar, co obsługuje przenoszenie między monitorami).
4. Strefy są zapisane jako ułamki (0…1) użytecznej powierzchni ekranu, więc jeden układ pasuje do każdej rozdzielczości. Układy są przypisane do UUID monitora.

**Dodawanie modułu**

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

### Budowanie, testy, benchmark

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` podpisuje aplikację stałą lokalną tożsamością, jeśli taka istnieje, dzięki czemu uprawnienie Dostępności przetrwa przebudowy; w przeciwnym razie podpisuje ad-hoc. Tożsamość wybierzesz zmienną `SIGN_IDENTITY`. `--bench` przepuszcza 6 000 zdarzeń przeciągania i wypisuje JSON.

### Wydajność (Apple silicon, build release)

| Miara | Wynik |
|---|---|
| CPU w spoczynku | 0 % (brak odpytywania po nadaniu uprawnień) |
| Pamięć w spoczynku | ≈ 30 MB |
| Wykrycie strefy na zdarzenie przeciągania | ≈ 0,2 µs (klatka przy 120 Hz to 8 300 µs) |
| Cała obsługa zdarzenia przeciągania | 0,003–0,03 ms |
| Przerysowanie nakładki przy zmianie podświetlenia | ≈ 1 ms |
| Wycieki w kodzie aplikacji (`leaks --atExit`) | 0 |
| Testy | 71 testów jednostkowych i wydajnościowych |

### Prywatność i bezpieczeństwo

- Brak analityki i telemetrii. Jedyne połączenie sieciowe to opcjonalne, anonimowe codzienne sprawdzenie wydań na GitHubie (do wyłączenia w Ustawieniach).
- Ustawienia: `~/Library/Application Support/Tessellarium/settings.json`.
- Dostępność służy wyłącznie do odczytu i zmiany pozycji oraz rozmiaru okien.

### Współtworzenie

Zgłoszenia i pull requesty są mile widziane. Przed wysłaniem pull requesta uruchom `swift test`.

---

## FAQ

**Jak przyciągać okna do własnych stref na Macu?**  
Zainstaluj Tessellarium, zezwól na Dostępność i przeciągnij okno z wciśniętym ⇧ Shift. Układ wybierzesz lub zaprojektujesz w edytorze (⌃⌥E).

**Czy jest alternatywa dla FancyZones na macOS?**  
Tak. Tessellarium przenosi ten sam pomysł, czyli własne układy stref z przyciąganiem i łączeniem stref, na Maca jako natywna, darmowa aplikacja open source.

**Jak podzielić 49-calowy monitor ultrawide na trzy lub więcej obszarów?**  
Wybierz szablon *Fokus w centrum* albo *3 / 4 kolumny* lub narysuj własny układ i przypisz go do monitora w pasku menu.

**Czym różni się od Rectangle, Magnet, Moom albo Loop?**  
To świetne narzędzia, zbudowane głównie wokół gotowych pozycji, takich jak połówki i tercje. Tessellarium opiera się na Twoich własnych układach stref dla każdego monitora, z wizualnym edytorem i przyciąganiem metodą przeciągnij i upuść. To najbardziej przydaje się na dużych i ultraszerokich ekranach.

**Czy działa z kilkoma monitorami?**  
Tak. Każdy monitor ma własny układ, a ⌃⌥←/→ po ostatniej strefie przenosi okno na kolejny monitor.

**Czy zbiera jakieś dane?**  
Nie. Jedyne, co wysyła, to anonimowe codzienne zapytanie do GitHuba o numer najnowszej wersji, i można je wyłączyć.

---

## Licencja

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium to niezależny projekt. Inspiruje się menedżerami okien opartymi na strefach, takimi jak Microsoft PowerToys FancyZones, ale nie jest powiązany z firmą Microsoft ani przez nią wspierany. PowerToys i FancyZones są znakami towarowymi Microsoft Corporation. macOS jest znakiem towarowym Apple Inc.*
