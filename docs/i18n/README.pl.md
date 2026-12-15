<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: darmowe narzędzia w stylu PowerToys dla macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Darmowe narzędzia w stylu PowerToys dla macOS: strefy okien dla dużych i ultrapanoramicznych monitorów, skróty z Windows na Macu, pomocnicy myszy, okna zawsze na wierzchu, zmiana nazw wielu plików i obszary robocze aplikacji.**

Darmowa i open source · natywny Swift · aplikacja w pasku menu · bez śledzenia

[English](../../README.md) · **Polski** · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Dla każdego](#dla-każdego) · [Dla programistów](#dla-programistów) · [FAQ](#faq)

**Nowość w 1.5.0:** 🗂️ Workspaces: zapisz aplikacje, z którymi pracujesz, i miejsca ich okien, a potem otwórz cały zestaw w strefach skrótem Ctrl + Option + Shift + 1…9. Z nim jest już wszystkie sześć zaplanowanych narzędzi. [Informacje o wydaniu](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Lista zmian](../../CHANGELOG.md)

</div>

---

## Dla każdego

### Czym jest Tessellarium?

Tessellarium to darmowa aplikacja open source w pasku menu, która przenosi **narzędzia w stylu PowerToys na Maca**. Zamiast osobnej aplikacji do każdej drobnostki masz jedną z kilkoma narzędziami (modułami) i włączasz tylko te, których potrzebujesz: układasz okna w strefach, używasz skrótów z Windows, znajdujesz kursor, trzymasz okno na wierzchu, zmieniasz nazwy wielu plików naraz i jednym skrótem otwierasz cały zestaw aplikacji, każdą na swoim miejscu.

<img src="../../docs/assets/suite.svg" alt="Moduły Tessellarium: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename i Workspaces" width="100%">

| | Moduł | Co robi | Wypróbuj |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Dzieli dowolny monitor, zwłaszcza ultrawide, na Twoje własne strefy i ustawia w nich okna. | Przeciągnij okno z wciśniętym **Shift** |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Przemapowuje klawisze i skróty. Szablon **Windows → Mac** sprawia, że Ctrl+C, Ctrl+V, Alt+Tab i Home/End działają jak na PC. | *Ustawienia → Keyboard Manager → Dodaj* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Pomaga znaleźć kursor na dużym ekranie, podświetla kliknięcia, pokazuje celownik. | Naciśnij dwa razy **Ctrl** |
| 📌 | **[Always On Top](#always-on-top)** | Trzyma okno nad innymi albo pokazuje jego podgląd na żywo w trybie obraz w obrazie. | Kliknij okno i naciśnij **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Zmienia nazwy wielu plików naraz: szukaj i zamień, wyrażenia regularne, numerowanie, wielkość liter, z podglądem i przyciskiem Cofnij. | Zaznacz pliki w Finderze i naciśnij **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Zapisuje zestaw aplikacji i miejsca ich okien, a potem jednym skrótem otwiera je wszystkie w strefach. | Menu → **Save current windows as a workspace**, potem **Ctrl + Option + Shift + 1** |

### Jedna aplikacja, wiele narzędzi

- 🧰 **Wybierz narzędzia.** Każdy moduł włączysz lub wyłączysz w Ustawieniach, a wszystkie mieszkają pod jedną ikoną w pasku menu.
- 🔒 **Prywatność.** Niczego nie zbiera, nie wymaga konta, ustawienia trzyma w jednym lokalnym pliku.
- 🌍 **Interfejs po angielsku i po polsku**, zgodnie z językiem macOS (do zmiany w Ustawieniach).
- 🔔 **Powiadomienia o nowych wersjach.** Raz dziennie aplikacja sprawdza wydania na GitHubie; gdy pojawi się nowa wersja, dostajesz powiadomienie macOS i baner w menu. Nic nie instaluje się samo, a w Ustawieniach można to wyłączyć.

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

### Zones

macOS potrafi ustawić okno na lewej albo prawej połowie ekranu. Na dużym lub ultraszerokim monitorze to za mało: chcesz trzech, czterech albo pięciu obszarów, szerokiego pośrodku i węższych po bokach. Tessellarium pozwala raz narysować takie obszary (**strefy**), a potem błyskawicznie wrzucać do nich okna.

<img src="../../docs/assets/how-it-works.svg" alt="Przytrzymaj Shift podczas przeciągania okna: pojawiają się szklane strefy, a okno wskakuje do podświetlonej" width="100%">

- 🪟 **Przyciąganie przeciągnięciem.** Przytrzymaj **⇧ Shift** i przeciągnij okno za pasek tytułu. Pojawią się strefy; puść okno nad jedną z nich, a wypełni ją.
- 🧩 **Kilka stref naraz.** Przytrzymaj dodatkowo **⌘ Command** i przejedź przez strefy albo upuść okno w przerwie między dwiema strefami.
- ⌨️ **Klawiatura.** Przenoś, rozciągaj i powiększaj okna bez dotykania myszy.
- 🎨 **Własne układy.** Kolumny, wiersze, siatki, szeroki obszar fokusu albo zupełnie wolny canvas. Przesuwaj strefy i zmieniaj ich rozmiar; krawędzie przyciągają się do siebie.
- 🖥️ **Osobny układ dla każdego monitora.** Ultrawide dostaje trzy kolumny, ekran laptopa dwie połówki. Zmiana jednym kliknięciem w pasku menu.

<img src="../../docs/assets/layouts.svg" alt="Wbudowane szablony: fokus w centrum, trzy kolumny, centrum z bokami, cztery kolumny, siatka" width="100%">

### Keyboard Manager

Keyboard Manager zmienia działanie klawiszy i skrótów we wszystkich aplikacjach albo tylko w wybranych. Jest dla osób, które na co dzień przesiadają się między Windowsem a Makiem, albo podłączają do Maca klawiaturę od PC.

**Start w trzech krokach**

1. Otwórz *Ustawienia → Keyboard Manager* i kliknij **Dodaj** przy szablonie, na przykład **Windows → Mac**.
2. Zezwól na **Monitorowanie wprowadzania**: *Ustawienia systemowe → Prywatność i ochrona → Monitorowanie wprowadzania → Tessellarium*. Moduł sam spróbuje ponownie, gdy tylko dostanie dostęp.
3. Gotowe. Ctrl+C kopiuje, Home skacze na początek linii, Alt+Tab przełącza aplikacje.

| Szablon | Co robi |
|---|---|
| **Windows → Mac** | **Ctrl + dowolna litera, cyfra lub znak interpunkcyjny** działa jak ⌘ Cmd, z Shiftem i bez: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R odśwież, Ctrl+L pasek adresu, Ctrl+T/W karty, Ctrl+Shift+T przywróć kartę, Ctrl+Shift+N okno prywatne i tak dalej. Dwa wyjątki: Ctrl+H i Ctrl+Q, bo ⌘H ukrywa, a ⌘Q zamyka aplikację. Ctrl+Y ponawia. Skróty z Ctrl + Option (np. te od Zones) zostają bez zmian. Home/End i Ctrl+Home/End jak na PC, Ctrl+←/→ skacze o słowo, Ctrl+Backspace usuwa słowo, Alt+Tab przełącza aplikacje, Alt+F4 zamyka okno, sam klawisz Win otwiera Spotlight, Print Screen i Win+Shift+S robią zrzuty ekranu. Terminale i maszyny wirtualne zostają po macowemu. Zestawy dodane wcześniej dostają nową regułę Ctrl automatycznie. |
| **Zamiana ⌃ i ⌘** | Control i Command zamieniają się miejscami wszędzie, także przy klikaniu. Najprostszy sposób, by Ctrl działał jak na PC. |
| **Klawiatura PC przy Macu** | Lewe Alt i Win zamieniają się miejscami, więc ⌘ jest tuż przy spacji jak na klawiaturze Maca. Prawy Alt (AltGr) zostaje, więc ą, ę, ś piszesz jak dotąd. |
| **Programista: nawigacja w tekście** | Tylko poruszanie się po tekście jak na PC: Home/End, Ctrl+Home/End, Ctrl+strzałki i Ctrl+Backspace. Skróty ⌘ zostają macowe. |

- **Własne przemapowania.** Kliknij **Własne przemapowanie**, nagraj klawisz lub skrót, który naciskasz, a potem ten, który ma zostać wysłany, albo wyłącz klawisz. Sam modyfikator może też coś robić po krótkim naciśnięciu (sam ⌘ otwiera Spotlight), a modyfikatory można zamienić tylko po jednej stronie klawiatury.
- **Wyjątki dla aplikacji.** Każdy zestaw reguł ma listy *Nie działa w* i *Tylko w*. Zestawy wyżej na liście mają pierwszeństwo.
- **Dobrze wiedzieć.** W polach haseł macOS włącza bezpieczne wprowadzanie i ukrywa klawiaturę przed wszystkimi aplikacjami, więc tam przemapowania nie działają. Klawiszy Caps Lock, fn/🌐 ani Touch ID nie da się przemapować. Reguły pasują do klawiszy, które naciskasz fizycznie.

### Mouse Utilities

Trzy małe pomocniki na duże i wielokrotne monitory, prezentacje i nagrania ekranu. Włączysz je i dostosujesz w *Ustawienia → Mouse Utilities*; podświetlanie i celownik mają też przełączniki w menu w pasku menu.

| Narzędzie | Co robi | Jak włączyć |
|---|---|---|
| 🔦 **Znajdź kursor** | Przyciemnia ekran i zostawia jasny krąg wokół kursora. Znika po kliknięciu, naciśnięciu klawisza albo po 3 sekundach bez ruchu. Wielkość kręgu i przyciemnienie da się zmienić. | Naciśnij dwa razy **Ctrl**, potrząśnij myszą albo naciśnij **Ctrl + Option + Shift + F** (klawiatura PC: Ctrl + Alt + Shift + F). Wybierasz jedno w ustawieniach. |
| 🟡 **Podświetlanie kliknięć** | Kolorowy krąg przy każdym kliknięciu: żółty dla lewego przycisku, różowy dla prawego. Kolory i rozmiar da się zmienić. | **Ctrl + Option + Shift + H** (klawiatura PC: Ctrl + Alt + Shift + H) włącza i wyłącza. |
| ➕ **Celownik** | Linie przez wszystkie ekrany, przecinające się na kursorze. Kolor, grubość, krycie i odstęp wokół kursora da się zmienić. | **Ctrl + Option + Shift + P** (klawiatura PC: Ctrl + Alt + Shift + P) włącza i wyłącza. |

„Znajdź kursor” działa od razu (dwa razy Ctrl), a podświetlanie i celownik są na start wyłączone. Efekty przepuszczają kliknięcia, istnieją tylko wtedy, gdy są widoczne, i nie potrzebują innych uprawnień niż Dostępność.

### Always On Top

Miej okno na widoku, gdy pracujesz w innych: rozmowę wideo, czat, notatki, log z budowania albo film. macOS nie daje aplikacjom publicznego sposobu na przypięcie cudzego okna, dlatego Tessellarium ma dwa tryby.

| Tryb | Co robi | Skrót |
|---|---|---|
| 📌 **Na wierzchu** | Prawdziwe okno działa normalnie. Gdy inne okno wyjdzie na przód, Tessellarium wyciąga przypięte z powrotem na wierzch (na ułamek sekundy może zostać zasłonięte). Oznacza je kolorowa ramka. | Kliknij okno i naciśnij **Ctrl + Option + T** (klawiatura PC: Ctrl + Alt + T). Ten sam skrót odpina. |
| 🖼️ **Podgląd na żywo** | Pływająca kopia okna na żywo, tylko do oglądania (obraz w obrazie), nad wszystkim, także nad aplikacjami na pełnym ekranie. Pojawia się w prawym górnym rogu; przeciągnij, żeby przesunąć, zmieniaj rozmiar z zachowaniem proporcji, przycisk zamknięcia po najechaniu, dwuklik przenosi do oryginału. | Kliknij okno i naciśnij **Ctrl + Option + Shift + T** (klawiatura PC: Ctrl + Alt + Shift + T). |

- Możesz przypiąć kilka okien. Są na liście w menu w pasku menu z przyciskiem odpinania, a zamknięte okna znikają z niej same. Drugi skrót na przypiętym oknie zmienia jego tryb.
- Gdy trzymasz wciśnięty przycisk myszy, nic nie jest wyciągane na wierzch, więc przeciąganie i zaznaczanie nigdy się nie przerywa.
- *Ustawienia → Always On Top*: ramka włączona lub wyłączona, jej kolor (domyślnie fioletowy) i grubość, krycie podglądu, skróty włączone lub wyłączone.
- **Podgląd na żywo** wymaga uprawnienia **Nagrywanie ekranu**, o które aplikacja zapyta przy pierwszym użyciu: *Ustawienia systemowe → Prywatność i ochrona → Nagrywanie ekranu i audio → Tessellarium*. Tryb **Na wierzchu** potrzebuje tylko Dostępności.

### PowerRename

Zmień nazwy dziesiątek albo setek plików za jednym razem, na przykład zdjęć z wakacji, faktur czy eksportów, i zobacz każdą nową nazwę, zanim cokolwiek się zmieni.

**Trzy sposoby na start**

1. Zaznacz pliki w Finderze i naciśnij **Ctrl + Option + R** (klawiatura PC: Ctrl + Alt + R). Za pierwszym razem macOS zapyta, czy Tessellarium może sterować Finderem (odczytuje tylko, które pliki są zaznaczone).
2. W Finderze: prawy przycisk → **Usługi** (albo **Szybkie czynności**) → **Rename with Tessellarium**.
3. Z menu Tessellarium → **Zmień nazwy plików…**, potem przeciągnij pliki do okna albo kliknij **Dodaj pliki…**.

| Opcja | Co robi |
|---|---|
| **Szukaj / Zamień na** | Domyślnie zwykły tekst. Włącz **Wyrażenia regularne**, żeby używać wzorców i grup (`$1`, `$2`). **Wielkość liter** i **Wszystkie wystąpienia** to przełączniki. |
| Numerowanie **{n}** | Wpisz `{n}` w *Zamień na* (np. `Zdjęcie {n}`), żeby ponumerować pliki. Wybierasz początek, krok i liczbę cyfr (001, 002…). |
| **Zmieniaj** | Tylko nazwa, Tylko rozszerzenie albo Nazwa i rozszerzenie. |
| **Litery** | Bez zmian, małe litery, WIELKIE LITERY, Każde Słowo Wielką albo Pierwsza wielka. |
| **Pliki / Foldery** | Wybierasz, czy zmieniać nazwy plików, folderów czy obu. |

- **Podgląd na żywo.** Każdy wiersz pokazuje obecną i nową nazwę. Nazwy, które by się powtórzyły albo których macOS nie przyjmie, są oznaczane i pomijane, więc nic nie zostaje nadpisane.
- **Bezpieczna zmiana i Cofnij.** Każdy plik dostaje najpierw tymczasową nazwę, a potem docelową, więc działają zamiany (a → b, b → a) i zmiany samej wielkości liter (zdjecie.JPG → zdjecie.jpg). **Cofnij** przywraca ostatnią zmianę.

### Workspaces

Zapisz aplikacje do jednego rodzaju pracy, na przykład edytor, przeglądarkę i komunikator, razem z monitorem i strefą każdego okna. Później jeden skrót uruchomi brakujące aplikacje i ułoży wszystkie okna z powrotem.

**Jak używać**

1. Ułóż okna tak, jak lubisz, najlepiej w strefach Zones.
2. W menu Tessellarium kliknij **Save current windows as a workspace** (albo **Save current windows** w *Settings → Workspaces*). Dla każdej widocznej aplikacji Tessellarium zapamięta jej przednie okno: monitor, strefę lub strefy, które zajmuje (albo pozycję, jeśli nie jest w strefie), i układ stref każdego monitora.
3. Później naciśnij **Ctrl + Option + Shift + 1…9** (klawiatura PC: Ctrl + Alt + Shift + 1…9) albo wybierz obszar w menu. Nieuruchomione aplikacje się otworzą, ukryte i zminimalizowane okna wrócą, a każde okno trafi do swojej strefy.

- **Edycja w *Settings → Workspaces*:** zmień nazwę, przesuń w górę lub w dół (miejsce na liście to numer 1…9), **Add app…**, wybierz miejsce każdej aplikacji (strefa, **Custom position** albo **Where the app opens it**), **Replace with current windows** albo usuń.
- **Opcje obszaru:** **Set zone layouts** przełącza też każdy monitor na zapisany układ stref; **Hide other apps** ukrywa aplikacje spoza obszaru.
- **Inne monitory?** Jeśli zapisanego monitora nie ma, jego okna trafiają na monitor na tej samej pozycji od lewej do prawej. Skróty można wyłączyć w *Settings → Workspaces*.

### Aktualizacje

Raz dziennie Tessellarium anonimowo pyta GitHub Releases, czy jest nowsza wersja. Gdy jest, na ikonie w pasku menu pojawia się kropka, w menu widać, co się zmieniło, z przyciskami **Pobierz** i **Pomiń tę wersję**, a macOS pokazuje jedno powiadomienie na każdą wersję. Nic nie pobiera się ani nie instaluje samo: **Pobierz** otwiera stronę wydania, a Ty podmieniasz aplikację w folderze Aplikacje. Ustawienia i układy zostają. Codzienne sprawdzanie i powiadomienie wyłączysz, a ręcznie sprawdzisz przyciskiem **Sprawdź teraz**, w *Ustawienia → Ogólne → Aktualizacje*.

### Skróty klawiszowe

Symbole to nazwy klawiszy Maca. Oto co znaczą i który to klawisz na klawiaturze od Windowsa (PC):

| Symbol | Klawisz Maca | Klawiatura PC |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Z szablonem *Klawiatura PC przy Macu* lewe Alt i Win zamieniają się miejscami, więc ⌘ to klawisz tuż przy spacji.

W aplikacji wybierasz, jak zapisywać skróty: *Ustawienia → Ogólne → Jak pokazywać klawisze* → **nazwy Maca** (Ctrl + Option + Shift + H, domyślnie), **nazwy z Windowsa** (Ctrl + Alt + Shift + H) albo **symbole Maca** (⌃⌥⇧H).

| Skrót | Działanie |
|---|---|
| ⇧ Shift + przeciągnij | Pokaż strefy i przyciągnij okno |
| ⇧ ⌘ + przeciągnij<br><sub>Shift + Command + przeciągnij · PC: Shift + Win + przeciągnij</sub> | Rozciągnij okno na kilka stref |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Przenieś okno do poprzedniej / następnej strefy (dalej na kolejny monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Rozciągnij okno na sąsiednią strefę |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Wrzuć okno do strefy 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Wypełnij cały ekran |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Otwórz edytor układów |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Znajdź kursor (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Włącz / wyłącz podświetlanie kliknięć |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Włącz / wyłącz celownik |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Przypnij / odepnij kliknięte okno na wierzchu (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Podgląd okna na żywo nad wszystkim |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Zmień nazwy plików zaznaczonych w Finderze (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Otwórz obszar roboczy 1…9 (Workspaces) |

Klawisze przeciągania zmienisz w *Ustawienia → Zones*.

---

## Dla programistów

### Architektura

<img src="../../docs/assets/modules.svg" alt="Architektura: aplikacja w pasku menu, rejestr modułów ze wspólnymi usługami, moduły Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename i Workspaces oraz kolejne moduły" width="100%">

Tessellarium to natywna aplikacja w pasku menu napisana w **Swift 5.9, SwiftUI i AppKit**, zbudowana jako pakiet Swift. Jest pomyślana jako zestaw narzędzi: każde narzędzie to **moduł** podłączany do wspólnego rdzenia (ustawienia, uprawnienia, skróty, zestaw UI).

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

**Jak działa Keyboard Manager**

Aktywny `CGEventTap` na poziomie HID działa na własnym wątku, więc zajęty wątek główny nigdy nie spowalnia pisania. Każde zdarzenie klawisza przechodzi przez `RemapCore`, czystą maszynę stanów z testami jednostkowymi: reguły pasują do klawiszy naciskanych fizycznie, przemapowany klawisz jest tworzony od nowa przez `CGEvent(keyboardEventSource:)`, więc jego znaki pasują do nowego klawisza, a zamiany modyfikatorów zmieniają tylko zdarzenia, których nie przejęła żadna reguła. Reguły są kompilowane dla aplikacji na pierwszym planie, więc wyjątki dla aplikacji nic nie kosztują podczas pisania. W polach haseł macOS włącza secure input i ukrywa klawisze przed każdym tapem, więc tam przemapowanie się wstrzymuje.

**Jak działa Mouse Utilities**

Monitory `NSEvent` obserwują mysz i klawisze modyfikujące tylko wtedy, gdy narzędzie ich potrzebuje. Czysta, przetestowana jednostkowo `MouseLogic` wykrywa podwójne Ctrl i potrząśnięcie myszą oraz liczy linie celownika. Każdy efekt to bezramkowy, przepuszczający kliknięcia `NSPanel` (`ignoresMouseEvents`) na każdym ekranie, który istnieje tylko, gdy jest widoczny, więc w spoczynku nic się nie rysuje.

**Jak działa Always On Top**

macOS nie daje aplikacjom publicznego API do zmiany poziomu cudzego okna. Dlatego tryb **Na wierzchu** ponownie podnosi prawdziwe okno przez `AXRaise`, gdy aktywuje się inna aplikacja albo inne okno wyjdzie na przód, do tego sprawdza co sekundę i wstrzymuje się, gdy wciśnięty jest przycisk myszy. Ramka to przepuszczający kliknięcia `NSPanel` trzymany tuż nad oknem. **Podgląd na żywo** przesyła jedno okno przez ScreenCaptureKit (`SCStream`, 30 kl./s) do bezramkowego, pływającego panelu widocznego na każdym biurku, także pełnoekranowym. Przypięcia są dopasowywane po `CGWindowID`, więc zamknięte okna znikają automatycznie.

**Jak działa PowerRename**

Czysty, przetestowany jednostkowo `RenameEngine` liczy każdą nową nazwę (szukaj i zamień albo `NSRegularExpression`, licznik `{n}`, wielkość liter, podział na nazwę i rozszerzenie) i sprawdza konflikty w każdym folderze. Zmiana jest dwufazowa: każdy element dostaje najpierw ukrytą nazwę tymczasową, potem docelową, od najgłębszych ścieżek, więc zmiana nazwy folderu nie psuje ścieżek w środku; przy błędzie element wraca do starej nazwy. Zaznaczenie z Findera przychodzi małym Apple Eventem (uprawnienie Automatyzacja), a pozycja w Usługach jest zadeklarowana w `Info.plist` (`NSServices`).

**Jak działa Workspaces**

Zapis odczytuje przez Accessibility API przednie standardowe okno każdej uruchomionej aplikacji i zamienia jego ramkę na miejsce: strefy bieżącego układu Zones, które zajmuje, albo pozycję względem widocznego obszaru ekranu. Dopasowaniem i wyborem monitora (zapisany identyfikator, potem ta sama pozycja od lewej, potem pierwszy) zajmuje się czysty, przetestowany `WorkspacePlanner`. `WorkspaceRunner` uruchamia brakujące aplikacje przez `NSWorkspace`, odkrywa je, czeka do 10 sekund na okno, przywraca je z Docka i ustawia ramkę przez `AXUIElement`, tak jak Zones przyciąga okno. Obszary robocze są zapisane w tym samym pliku JSON co reszta ustawień.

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
| Testy | 115 testów jednostkowych i wydajnościowych |

### Prywatność i bezpieczeństwo

- Brak analityki i telemetrii. Jedyne połączenie sieciowe to opcjonalne, anonimowe codzienne sprawdzenie wydań na GitHubie (do wyłączenia w Ustawieniach).
- Ustawienia: `~/Library/Application Support/Tessellarium/settings.json`.
- Dostępność służy wyłącznie do odczytu i zmiany pozycji oraz rozmiaru okien.
- Keyboard Manager potrzebuje **Monitorowania wprowadzania**, żeby widzieć naciśnięcia klawiszy. Zmienia je w locie i nigdy nie zapisuje, nie loguje ani nie wysyła tego, co piszesz.
- Mouse Utilities nie potrzebuje dodatkowych uprawnień. Efekty przepuszczają kliknięcia, widać je tylko na Twoim ekranie i niczego nie nagrywają.
- Always On Top: podgląd na żywo używa Nagrywania ekranu tylko po to, żeby pokazać jedno wybrane okno na Twoim ekranie. Nic nie jest zapisywane ani wysyłane. Tryb **Na wierzchu** potrzebuje tylko Dostępności.
- PowerRename zmienia nazwy tylko plików, które dodasz, i najpierw pokazuje każdą nową nazwę. Żeby odczytać zaznaczenie w Finderze, raz prosi o uprawnienie **Automatyzacja** dla Findera (*Ustawienia systemowe → Prywatność i ochrona → Automatyzacja*).
- Workspaces korzysta z tego samego uprawnienia Dostępność co Zones. Obszar roboczy przechowuje tylko identyfikatory i nazwy aplikacji, identyfikatory monitorów i pozycje okien, w lokalnym pliku ustawień.

### Współtworzenie

Zgłoszenia i pull requesty są mile widziane. Przed wysłaniem pull requesta uruchom `swift test`.

---

## FAQ

**Jak przyciągać okna do własnych stref na Macu?**  
Zainstaluj Tessellarium, zezwól na Dostępność i przeciągnij okno z wciśniętym ⇧ Shift. Układ wybierzesz lub zaprojektujesz w edytorze (⌃⌥E = Control+Option+E).

**Czy jest alternatywa dla FancyZones na macOS?**  
Tak. Tessellarium przenosi ten sam pomysł, czyli własne układy stref z przyciąganiem i łączeniem stref, na Maca jako natywna, darmowa aplikacja open source.

**Jak podzielić 49-calowy monitor ultrawide na trzy lub więcej obszarów?**  
Wybierz szablon *Fokus w centrum* albo *3 / 4 kolumny* lub narysuj własny układ i przypisz go do monitora w pasku menu.

**Czym różni się od Rectangle, Magnet, Moom albo Loop?**  
To świetne narzędzia, zbudowane głównie wokół gotowych pozycji, takich jak połówki i tercje. Tessellarium opiera się na Twoich własnych układach stref dla każdego monitora, z wizualnym edytorem i przyciąganiem metodą przeciągnij i upuść. To najbardziej przydaje się na dużych i ultraszerokich ekranach.

**Czy działa z kilkoma monitorami?**  
Tak. Każdy monitor ma własny układ, a ⌃⌥←/→ (Control+Option+←/→) po ostatniej strefie przenosi okno na kolejny monitor.

**Czy zbiera jakieś dane?**  
Nie. Jedyne, co wysyła, to anonimowe codzienne zapytanie do GitHuba o numer najnowszej wersji, i można je wyłączyć.

**Jak używać skrótów z Windowsa na Macu?**  
Dodaj szablon *Windows → Mac* w Keyboard Managerze. Ctrl+C/V/X/Z, Home/End, Ctrl+strzałki, Alt+Tab i Alt+F4 zaczną działać jak w Windowsie, a terminale i maszyny wirtualne zostaną po macowemu.

**Czy jest prostsza, darmowa alternatywa dla Karabiner-Elements?**  
Do codziennego przemapowania tak. Keyboard Manager daje gotowe szablony, nagrywanie własnych przemapowań i wyjątki dla aplikacji w zwykłym oknie ustawień, bez plików konfiguracyjnych i bez systemowego sterownika. Do bardzo złożonych reguł Karabiner-Elements nadal jest najlepszy.

**Czy mogę używać klawiatury od PC z Makiem?**  
Tak. Szablon *Klawiatura PC przy Macu* zamienia lewe Alt i Win, więc ⌘ jest przy spacji, a prawy Alt (AltGr) dalej pisze polskie litery.

**Czy Keyboard Manager zapisuje to, co piszę?**  
Nie. Zmienia zdarzenia klawiszy w locie i nigdy ich nie zapisuje ani nie wysyła. macOS prosi o Monitorowanie wprowadzania, bo każda aplikacja przemapowująca klawisze musi widzieć ich naciśnięcia.

**Jak zaktualizować Tessellarium?**  
Aplikacja raz dziennie sprawdza GitHub i pokazuje kropkę na ikonie w pasku menu, gdy wyjdzie nowa wersja. Kliknij **Pobierz** i podmień aplikację w folderze Aplikacje. Ustawienia i układy zostają. Wszystkie zmiany są w [historii zmian](../../CHANGELOG.md).

**Jak znaleźć kursor myszy na dużym lub ultraszerokim monitorze?**  
Naciśnij dwa razy Ctrl. Mouse Utilities przyciemni ekran i pokaże jasny krąg wokół kursora. Możesz też potrząsnąć myszą albo nacisnąć Ctrl + Option + Shift + F (na klawiaturze PC: Ctrl + Alt + Shift + F).

**Jak podświetlać kliknięcia myszą podczas nagrywania ekranu lub prezentacji na Macu?**  
Włącz podświetlanie kliknięć skrótem Ctrl + Option + Shift + H albo w menu. Każde kliknięcie pokaże kolorowy krąg: żółty dla lewego, różowy dla prawego.

**Czy aplikacja może pokazywać skróty nazwami klawiszy z Windowsa?**  
Tak. W *Ustawienia → Ogólne → Jak pokazywać klawisze* wybierz nazwy z Windowsa (Ctrl, Alt, Win), nazwy Maca (Ctrl, Option, Cmd) albo symbole Maca (⌃ ⌥ ⌘).

**Jak trzymać okno zawsze na wierzchu na Macu?**  
Kliknij okno i naciśnij Ctrl + Option + T (na klawiaturze PC: Ctrl + Alt + T). Always On Top wyciąga je z powrotem nad inne okna, gdy coś je zasłoni, i oznacza kolorową ramką. Ten sam skrót odpina.

**Czy na macOS da się zrobić obraz w obrazie z dowolnego okna?**  
Tak. Naciśnij Ctrl + Option + Shift + T na oknie, a jego podgląd na żywo zawiśnie nad wszystkim, nawet nad aplikacjami na pełnym ekranie. Służy tylko do oglądania; dwuklik przenosi do oryginału. Wymaga uprawnienia Nagrywanie ekranu.

**Jak zmienić nazwy wielu plików naraz na Macu?**  
Zaznacz pliki w Finderze i naciśnij Ctrl + Option + R (na klawiaturze PC: Ctrl + Alt + R). PowerRename otworzy się z tymi plikami; wpisz, co znaleźć i na co zamienić, sprawdź podgląd i kliknij **Zmień nazwy**. **Cofnij** przywraca stare nazwy.

**Czy jest PowerRename dla macOS z wyrażeniami regularnymi i numerowaniem?**  
Tak. PowerRename w Tessellarium obsługuje wyrażenia regularne z grupami ($1, $2), numerowanie `{n}` z początkiem, krokiem i liczbą cyfr, zmianę wielkości liter oraz zmianę samej nazwy albo samego rozszerzenia, z podglądem na żywo, który pomija konflikty.

**Jak otworzyć zestaw aplikacji jednym skrótem na Macu?**  
Ułóż okna aplikacji i kliknij **Save current windows as a workspace** w menu Tessellarium. Naciśnij Ctrl + Option + Shift + 1 (na klawiaturze PC: Ctrl + Alt + Shift + 1), aby otworzyć pierwszy obszar: brakujące aplikacje się uruchomią, a każde okno wróci do swojej strefy.

**Czy jest PowerToys Workspaces dla macOS?**  
Tak. Moduł Workspaces w Tessellarium zapisuje aplikacje razem z monitorem i strefą i przywraca je jednym skrótem (do dziewięciu obszarów). Współpracuje z układami Zones i radzi sobie, gdy brakuje monitora.

---

## Licencja

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium to niezależny projekt. Inspiruje się menedżerami okien opartymi na strefach, takimi jak Microsoft PowerToys FancyZones, ale nie jest powiązany z firmą Microsoft ani przez nią wspierany. PowerToys i FancyZones są znakami towarowymi Microsoft Corporation. macOS jest znakiem towarowym Apple Inc.*
