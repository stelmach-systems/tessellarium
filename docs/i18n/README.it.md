<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: strumenti gratuiti in stile PowerToys per macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Strumenti gratuiti in stile PowerToys per macOS: zone per le finestre su monitor grandi e ultrawide, scorciatoie di Windows sul Mac, aiuti per il mouse, finestre sempre in primo piano, rinomina di file in blocco e spazi di lavoro di app.**

Gratuito e open source · Swift nativo · app nella barra dei menu · nessun tracciamento

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Italiano** · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Per tutti](#per-tutti) · [Per sviluppatori](#per-sviluppatori) · [FAQ](#faq)

**Novità in 1.5.0:** 🗂️ Workspaces: salva le app con cui lavori e la posizione delle loro finestre, poi apri l'intero gruppo nelle sue zone con Ctrl + Option + Shift + 1…9. Con questo ci sono tutti e sei gli strumenti previsti. [Note di rilascio](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Changelog](../../CHANGELOG.md)

</div>

---

## Per tutti

### Che cos'è Tessellarium?

Tessellarium è un'app gratuita e open source per la barra dei menu che porta **strumenti in stile PowerToys sul Mac**. Invece di un'app diversa per ogni piccola esigenza, hai un'unica app con più strumenti (moduli) e attivi solo quelli che ti servono: disporre le finestre in zone, usare le scorciatoie di Windows, trovare il puntatore, tenere una finestra in primo piano, rinominare molti file insieme e aprire con una scorciatoia un intero gruppo di app, ognuna al suo posto.

<img src="../../docs/assets/suite.svg" alt="Moduli di Tessellarium: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename e Workspaces" width="100%">

| | Modulo | Cosa fa | Provalo |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Divide qualsiasi monitor, soprattutto un ultrawide, in zone tue e vi aggancia le finestre. | Trascina una finestra tenendo premuto **Maiusc** |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Rimappa tasti e scorciatoie. Il modello **Windows → Mac** fa funzionare Ctrl+C, Ctrl+V, Alt+Tab e Home/Fine come su PC. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Trova il puntatore sugli schermi grandi, evidenzia i clic, mostra un mirino. | Premi **Ctrl** due volte |
| 📌 | **[Always On Top](#always-on-top)** | Tiene una finestra sopra le altre o ne fa fluttuare un'anteprima dal vivo picture-in-picture. | Fai clic su una finestra, poi **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Rinomina molti file insieme: cerca e sostituisci, espressioni regolari, numerazione, maiuscole/minuscole, con anteprima e Annulla. | Seleziona i file nel Finder, poi **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Salva un gruppo di app e la posizione delle loro finestre, poi le riapre tutte nelle loro zone con una scorciatoia. | Menu → **Save current windows as a workspace**, poi **Ctrl + Option + Shift + 1** |

### Un'app, tanti strumenti

- 🧰 **Scegli i tuoi strumenti.** Ogni modulo si attiva o disattiva nelle impostazioni, e tutti stanno sotto un'unica icona nella barra dei menu.
- 🔒 **Privato.** Non raccoglie nulla, non serve un account e salva le impostazioni in un unico file locale.
- 🌍 **Interfaccia in inglese e polacco**, in base alla lingua di macOS (modificabile nelle Impostazioni).
- 🔔 **Avvisi di aggiornamento.** Una volta al giorno l'app controlla le release su GitHub; quando esce una nuova versione ricevi una notifica di macOS e un avviso nel menu. Non installa nulla da sola e puoi disattivarlo nelle Impostazioni.

### Installazione

> Requisiti: macOS 14 Sonoma o successivo (Apple silicon o Intel).

Scarica l'ultimo `Tessellarium-x.y.z.zip` da [Releases](https://github.com/stelmach-systems/tessellarium/releases), estrailo e trascina **Tessellarium.app** in Applicazioni. L'app è firmata ma non notarizzata da Apple, quindi la prima volta fai clic destro e scegli **Apri** (oppure Impostazioni di Sistema → Privacy e sicurezza → **Apri comunque**). Preferisci compilarla? Bastano due minuti:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

Al primo avvio consenti l'accesso ad **Accessibilità**: *Impostazioni di Sistema → Privacy e sicurezza → Accessibilità → Tessellarium*. macOS lo richiede a ogni app che sposta le finestre di altre app.

### Zones

macOS sa mettere una finestra nella metà sinistra o destra dello schermo. Su un monitor grande o ultrawide non basta: vuoi tre, quattro o cinque aree, una larga al centro e altre strette ai lati. Con Tessellarium disegni queste aree (**zone**) una volta e poi ci rilasci le finestre all'istante.

<img src="../../docs/assets/how-it-works.svg" alt="Tieni premuto Shift mentre trascini una finestra: appaiono zone in vetro e la finestra si aggancia a quella evidenziata" width="100%">

- 🪟 **Aggancio trascinando.** Tieni premuto **⇧ Shift** mentre trascini una finestra dalla barra del titolo. Appaiono le zone; rilascia sopra una e la finestra la riempie.
- 🧩 **Più zone insieme.** Tieni premuto anche **⌘ Command** e passa sopra più zone, oppure rilascia la finestra nello spazio tra due zone.
- ⌨️ **Da tastiera.** Sposta, allarga e ingrandisci le finestre senza toccare il mouse.
- 🎨 **Layout tutti tuoi.** Colonne, righe, griglie, un'ampia area di focus o una tela completamente libera. Sposta e ridimensiona le zone; i bordi si agganciano tra loro.
- 🖥️ **Un layout per monitor.** L'ultrawide ha tre colonne, lo schermo del portatile due metà. Cambi con un clic dalla barra dei menu.

<img src="../../docs/assets/layouts.svg" alt="Modelli integrati: focus centrale, tre colonne, centro con lati divisi, quattro colonne, griglia" width="100%">

### Keyboard Manager

Keyboard Manager cambia ciò che fanno tasti e scorciatoie, in tutte le app o solo in quelle che scegli. È pensato per chi passa ogni giorno da Windows a Mac, o usa una tastiera da PC con un Mac.

**Inizia in tre passi**

1. Apri *Settings → Keyboard Manager* e fai clic su **Add** accanto a un modello, per esempio **Windows → Mac**.
2. Consenti il **Monitoraggio dell'input**: *Impostazioni di Sistema → Privacy e sicurezza → Monitoraggio dell'input → Tessellarium*. Il modulo riprova da solo appena l'accesso è concesso.
3. Fatto. Ctrl+C copia, Home va a inizio riga, Alt+Tab cambia app.

| Modello | Cosa fa |
|---|---|
| **Windows → Mac** | **Ctrl + qualsiasi lettera, cifra o segno di punteggiatura** funziona come ⌘ Cmd, con o senza Maiusc: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R ricarica, Ctrl+L barra degli indirizzi, Ctrl+T/W schede, Ctrl+Maiusc+T riapri scheda, Ctrl+Maiusc+N finestra privata e così via. Due eccezioni: Ctrl+H e Ctrl+Q, perché ⌘H nasconde e ⌘Q chiude un'app. Ctrl+Y ripete. Le scorciatoie con Ctrl + Option (come quelle di Zones) restano invariate. Home/Fine e Ctrl+Home/Fine come su PC, Ctrl+←/→ salta di parola, Ctrl+Backspace cancella una parola, Alt+Tab cambia app, Alt+F4 chiude la finestra, il tasto Win da solo apre Spotlight, Stamp e Win+Shift+S fanno screenshot. Terminali e macchine virtuali mantengono il layout Mac. I gruppi aggiunti prima ricevono la nuova regola Ctrl automaticamente. |
| **Swap ⌃ and ⌘** | Control e Command si scambiano di posto ovunque, anche nei clic. Il modo più semplice per far funzionare Ctrl come su PC. |
| **PC keyboard on a Mac** | Alt e Win di sinistra si scambiano, così ⌘ sta accanto alla barra spaziatrice come su una tastiera Mac. Alt destro (AltGr) resta, quindi le lettere accentate si digitano come prima. |
| **Developer: text navigation** | Solo il movimento nel testo come su PC: Home/Fine, Ctrl+Home/Fine, Ctrl+frecce e Ctrl+Backspace. Le scorciatoie con ⌘ restano da Mac. |

- **Rimappature tue.** Fai clic su **Custom remap**, registra il tasto o la scorciatoia che premi e poi quella da inviare, oppure disattiva il tasto. Un modificatore può anche fare qualcosa se premuto da solo (⌘ da solo apre Spotlight), e i modificatori si possono scambiare su un solo lato della tastiera.
- **Eccezioni per app.** Ogni gruppo di regole ha le liste *Off in* e *Only in*. I gruppi più in alto hanno la precedenza.
- **Buono a sapersi.** Nei campi password macOS attiva l'input sicuro e nasconde la tastiera a tutte le app, quindi lì le rimappature si fermano. Bloc Maiusc, fn/🌐 e Touch ID non si possono rimappare. Le regole valgono per i tasti che premi fisicamente.

### Mouse Utilities

Tre piccoli aiuti per monitor grandi o multipli, presentazioni e registrazioni dello schermo. Attivali e regolali in *Settings → Mouse Utilities*; evidenziazione e mirino hanno anche interruttori nel menu della barra dei menu.

| Strumento | Cosa fa | Come si avvia |
|---|---|---|
| 🔦 **Find my mouse** | Scurisce lo schermo e lascia un cerchio luminoso attorno al puntatore. Sparisce con un clic, un tasto o dopo 3 secondi senza movimento. Dimensione del cerchio e oscuramento regolabili. | Premi **Ctrl** due volte, scuoti il mouse o premi **Ctrl + Option + Shift + F** (tastiera PC: Ctrl + Alt + Maiusc + F). Si sceglie nelle impostazioni. |
| 🟡 **Click highlighter** | Un anello colorato a ogni clic: giallo per il tasto sinistro, rosa per il destro. Colori e dimensione regolabili. | **Ctrl + Option + Shift + H** (tastiera PC: Ctrl + Alt + Maiusc + H) lo accende e lo spegne. |
| ➕ **Crosshairs** | Linee su tutti gli schermi che si incrociano sul puntatore. Colore, spessore, opacità e spazio attorno al puntatore regolabili. | **Ctrl + Option + Shift + P** (tastiera PC: Ctrl + Alt + Maiusc + P) lo accende e lo spegne. |

Find my mouse è attivo da subito (Ctrl due volte); evidenziazione e mirino partono spenti. Gli effetti lasciano passare i clic, esistono solo mentre sono visibili e non richiedono permessi oltre ad Accessibilità.

### Always On Top

Tieni una finestra in vista mentre lavori nelle altre: una videochiamata, una chat, appunti, un log di build o un video. macOS non offre alle app un modo pubblico per fissare la finestra di un'altra app, perciò Tessellarium ha due modalità.

| Modalità | Cosa fa | Scorciatoia |
|---|---|---|
| 📌 **On top** | La finestra vera resta del tutto utilizzabile. Ogni volta che un'altra finestra passa davanti, Tessellarium riporta in cima quella fissata (può restare coperta per una frazione di secondo). Una cornice colorata la segnala. | Fai clic sulla finestra, poi **Ctrl + Option + T** (tastiera PC: Ctrl + Alt + T). La stessa scorciatoia la sblocca. |
| 🖼️ **Live preview** | Una copia dal vivo e fluttuante della finestra, solo da guardare (picture-in-picture), sopra tutto, anche sulle app a schermo intero. Compare in alto a destra; trascinala per spostarla, ridimensionala a proporzioni fisse, pulsante di chiusura al passaggio del mouse, doppio clic per andare all'originale. | Fai clic sulla finestra, poi **Ctrl + Option + Shift + T** (tastiera PC: Ctrl + Alt + Maiusc + T). |

- Puoi fissare più finestre. Sono elencate nel menu della barra dei menu con un pulsante per sbloccarle, e quelle chiuse spariscono da sole. L'altra scorciatoia su una finestra fissata ne cambia la modalità.
- Mentre tieni premuto un tasto del mouse non viene portato in cima nulla, quindi trascinare e selezionare non si interrompe mai.
- *Settings → Always On Top*: cornice sì o no, colore (viola per impostazione predefinita) e spessore, opacità dell'anteprima, scorciatoie sì o no.
- **Live preview** richiede il permesso **Registrazione schermo**, chiesto al primo utilizzo: *Impostazioni di Sistema → Privacy e sicurezza → Registrazione schermo e audio di sistema → Tessellarium*. **On top** richiede solo Accessibilità.

### PowerRename

Rinomina decine o centinaia di file in un colpo, per esempio foto delle vacanze, fatture o esportazioni, e vedi ogni nuovo nome prima che cambi qualcosa.

**Tre modi per iniziare**

1. Seleziona i file nel Finder e premi **Ctrl + Option + R** (tastiera PC: Ctrl + Alt + R). La prima volta macOS chiede se Tessellarium può controllare il Finder (legge solo quali file sono selezionati).
2. Nel Finder, clic destro → **Servizi** (o **Azioni rapide**) → **Rename with Tessellarium**.
3. Dal menu di Tessellarium → **Rename files…**, poi trascina i file nella finestra o fai clic su **Add files…**.

| Opzione | Cosa fa |
|---|---|
| **Search for / Replace with** | Testo semplice per impostazione predefinita. Attiva **Regular expressions** per usare schemi e gruppi (`$1`, `$2`). **Match case** e **All occurrences** sono interruttori. |
| **{n}** | Metti `{n}` in *Replace with* (es. `Foto {n}`) per numerare i file. Scegli inizio, passo e cifre (001, 002…). |
| **Apply to** | Name only, Extension only o Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case o Sentence case. |
| **Files / Folders** | Scegli se rinominare file, cartelle o entrambi. |

- **Anteprima dal vivo.** Ogni riga mostra il nome attuale e quello nuovo. I nomi che andrebbero in conflitto o che macOS non accetta vengono segnalati e saltati, quindi nulla viene mai sovrascritto.
- **Rinomina sicura e Annulla.** Ogni file riceve prima un nome temporaneo e poi quello finale, così funzionano gli scambi (a → b, b → a) e i cambi solo di maiuscole (foto.JPG → foto.jpg). **Undo** ripristina l'ultima rinomina.

### Workspaces

Salva le app di un tipo di lavoro, per esempio editor, browser e chat, insieme al monitor e alla zona di ogni finestra. Più tardi una scorciatoia apre le app mancanti e rimette ogni finestra al suo posto.

**Come si usa**

1. Disponi le finestre come preferisci, meglio se nelle zone.
2. Nel menu di Tessellarium fai clic su **Save current windows as a workspace** (o **Save current windows** in *Settings → Workspaces*). Per ogni app visibile Tessellarium ricorda la finestra in primo piano: il monitor, la zona o le zone che occupa (o la posizione se non è in una zona) e il layout delle zone di ogni monitor.
3. Poi premi **Ctrl + Option + Shift + 1…9** (tastiera PC: Ctrl + Alt + Shift + 1…9) o scegli lo spazio nel menu. Le app non aperte si avviano, le finestre nascoste e ridotte tornano e ogni finestra va nella sua zona.

- **Modificalo in *Settings → Workspaces*:** rinominalo, spostalo su o giù (la posizione nella lista è il suo numero 1…9), **Add app…**, scegli dove va ogni app (una zona, **Custom position** o **Where the app opens it**), **Replace with current windows** o eliminalo.
- **Opzioni per ogni spazio:** **Set zone layouts** imposta anche ogni monitor sul layout salvato; **Hide other apps** nasconde tutte le app che non fanno parte dello spazio.
- **Monitor diversi?** Se un monitor salvato non c'è, le sue finestre vanno sul monitor nella stessa posizione da sinistra a destra. Le scorciatoie si possono disattivare in *Settings → Workspaces*.

### Aggiornamenti

Una volta al giorno Tessellarium chiede a GitHub Releases, in modo anonimo, se esiste una versione più recente. Se c'è, sull'icona nella barra dei menu compare un punto, il menu mostra le novità con **Download** e **Skip this version** e ricevi una notifica di macOS per ogni versione. Nulla si scarica o si installa da solo: **Download** apre la pagina della release e sostituisci tu l'app in Applicazioni. Impostazioni e layout restano. Disattiva il controllo quotidiano o la notifica, oppure premi **Check now**, in *Settings → General → Updates*.

### Scorciatoie da tastiera

I simboli sono nomi di tasti del Mac. Ecco cosa significano e qual è il tasto su una tastiera Windows (PC):

| Simbolo | Tasto Mac | Tastiera PC |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Con il modello *PC keyboard on a Mac* Alt e Win di sinistra si scambiano, quindi ⌘ diventa il tasto accanto alla barra spaziatrice.

Nell'app scegli come scrivere le scorciatoie: *Settings → General → Show keys as* → **nomi Mac** (Ctrl + Option + Shift + H, predefinito), **nomi Windows** (Ctrl + Alt + Shift + H) o **simboli Mac** (⌃⌥⇧H).

| Scorciatoia | Azione |
|---|---|
| ⇧ Shift + trascina | Mostra le zone e aggancia la finestra |
| ⇧ ⌘ + trascina<br><sub>Shift + Command + trascina · PC: Shift + Win + trascina</sub> | Estendi su più zone |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Sposta la finestra nella zona precedente / successiva (poi sul monitor seguente) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Allarga la finestra sulla zona vicina |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Metti la finestra nella zona 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Riempi tutto lo schermo |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Apri l'editor dei layout |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Trova il mouse (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Attiva / disattiva l'evidenziazione dei clic |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Attiva / disattiva il mirino |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Fissa / sblocca in primo piano la finestra cliccata (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Anteprima dal vivo della finestra sopra tutto |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Rinomina i file selezionati nel Finder (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Apri lo spazio di lavoro 1…9 (Workspaces) |

I tasti per il trascinamento si cambiano in *Impostazioni → Zones*.

---

## Per sviluppatori

### Architettura

<img src="../../docs/assets/modules.svg" alt="Architettura: app nella barra dei menu, registro dei moduli con servizi condivisi, moduli Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename e Workspaces e moduli futuri" width="100%">

Tessellarium è un'app nativa per la barra dei menu in **Swift 5.9, SwiftUI e AppKit**, costruita come Swift Package. È pensata come una suite: ogni strumento è un **modulo** che si collega a un nucleo comune (impostazioni, permessi, scorciatoie, kit UI).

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

**Come funziona Keyboard Manager**

Un `CGEventTap` attivo a livello HID gira su un thread dedicato, così un thread principale impegnato non rallenta mai la digitazione. Ogni evento di tasto passa da `RemapCore`, una macchina a stati pura con test unitari: le regole corrispondono ai tasti premuti fisicamente, un tasto rimappato viene ricreato con `CGEvent(keyboardEventSource:)` in modo che i suoi caratteri corrispondano al nuovo tasto, e gli scambi di modificatori riscrivono solo gli eventi che nessuna regola ha preso. Le regole sono compilate per l'app in primo piano, quindi le eccezioni per app non costano nulla durante la digitazione. Nei campi password macOS attiva il secure input e nasconde i tasti a ogni tap, perciò lì la rimappatura si ferma.

**Come funziona Mouse Utilities**

I monitor `NSEvent` osservano mouse e tasti modificatori solo mentre uno strumento ne ha bisogno. `MouseLogic`, logica pura con test unitari, riconosce il doppio Ctrl e lo scuotimento del mouse e calcola le linee del mirino. Ogni effetto è un `NSPanel` senza bordi che lascia passare i clic (`ignoresMouseEvents`), uno per schermo, ed esiste solo mentre è visibile: a riposo non si disegna nulla.

**Come funziona Always On Top**

macOS non offre alle app un'API pubblica per cambiare il livello delle finestre di altre app. Per questo **On top** riporta in cima la finestra vera con `AXRaise` ogni volta che si attiva un'altra app o una finestra passa davanti, più un controllo di sicurezza ogni secondo, e si ferma mentre un tasto del mouse è premuto. La cornice è un `NSPanel` che lascia passare i clic, appena sopra la finestra. **Live preview** trasmette quella sola finestra con ScreenCaptureKit (`SCStream`, 30 fps) in un pannello fluttuante senza bordi presente in tutti gli Spazi, anche a schermo intero. Le finestre fissate sono riconosciute dal `CGWindowID`, quindi quelle chiuse vengono rimosse automaticamente.

**Come funziona PowerRename**

`RenameEngine`, logica pura con test unitari, calcola ogni nuovo nome (cerca e sostituisci o `NSRegularExpression`, contatore `{n}`, maiuscole, separazione di nome ed estensione) e controlla i conflitti per cartella. L'applicazione avviene in due fasi: ogni elemento passa prima a un nome temporaneo nascosto e poi a quello finale, partendo dai percorsi più profondi, così rinominare una cartella non rompe i percorsi al suo interno; in caso di errore l'elemento torna al nome originale. La selezione del Finder arriva con un piccolo Apple Event (permesso Automazione) e il servizio è dichiarato in `Info.plist` (`NSServices`).

**Come funziona Workspaces**

Al salvataggio Tessellarium legge con l'API di Accessibilità la finestra standard in primo piano di ogni app aperta e trasforma il suo riquadro in una posizione: le zone del layout Zones attuale che occupa, oppure una posizione relativa all'area visibile dello schermo. `WorkspacePlanner`, logica pura con test unitari, fa questo abbinamento e sceglie il monitor (ID salvato, altrimenti lo stesso indice da sinistra a destra, altrimenti il primo). `WorkspaceRunner` avvia le app mancanti con `NSWorkspace`, le mostra, attende fino a 10 secondi una finestra, la ripristina dal Dock e ne imposta il riquadro con `AXUIElement`, proprio come Zones aggancia una finestra. Gli spazi sono salvati nello stesso JSON delle impostazioni.

**Come funziona Zones**

1. Un `CGEventTap` in sola lettura osserva i trascinamenti con il tasto sinistro. Al primo evento trova la finestra sotto il cursore (`AXUIElementCopyElementAtPosition`) e verifica che si stia davvero spostando, non ridimensionando né selezionando testo.
2. Finché il tasto è premuto, il cursore viene confrontato con i rettangoli delle zone in cache; un `NSPanel` trasparente ai clic disegna le zone con la sfocatura `NSVisualEffectView`.
3. Al rilascio la finestra viene ridimensionata e spostata con `AXUIElementSetAttributeValue` (dimensione → posizione → dimensione, che gestisce gli spostamenti tra monitor).
4. Le zone sono salvate come frazioni (0…1) dell'area utile dello schermo, quindi un layout va bene per ogni risoluzione. I layout sono assegnati per UUID del display.

**Aggiungere un modulo**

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

### Compilare, testare, misurare

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` firma con un'identità locale stabile se esiste, così il permesso di Accessibilità sopravvive alle ricompilazioni; altrimenti firma ad hoc. Scegli l'identità con `SIGN_IDENTITY`. `--bench` esegue 6 000 eventi di trascinamento e stampa JSON.

### Prestazioni (Apple silicon, build release)

| Metrica | Risultato |
|---|---|
| CPU a riposo | 0 % (nessun polling dopo il permesso) |
| Memoria a riposo | ≈ 30 MB |
| Rilevamento zona per evento di trascinamento | ≈ 0,2 µs (un fotogramma a 120 Hz dura 8 300 µs) |
| Gestione completa di un evento | 0,003–0,03 ms |
| Ridisegno della sovrapposizione al cambio di evidenziazione | ≈ 1 ms |
| Leak nel codice dell'app (`leaks --atExit`) | 0 |
| Test | 115 test unitari e di prestazioni |

### Privacy e sicurezza

- Nessuna analitica, nessuna telemetria. L'unica connessione è un controllo giornaliero, anonimo e facoltativo delle release su GitHub (disattivabile nelle Impostazioni).
- Impostazioni in `~/Library/Application Support/Tessellarium/settings.json`.
- L'Accessibilità serve solo a leggere e impostare posizione e dimensione delle finestre.
- Keyboard Manager richiede il **Monitoraggio dell'input** per vedere i tasti premuti. Li modifica al volo e non salva, registra né invia mai ciò che scrivi.
- Mouse Utilities non richiede permessi aggiuntivi. Gli effetti lasciano passare i clic, si vedono solo sul tuo schermo e non registrano nulla.
- Always On Top: l'anteprima dal vivo usa la Registrazione schermo solo per mostrare sul tuo schermo la finestra scelta. Nulla viene salvato o inviato. La modalità **On top** richiede solo Accessibilità.
- PowerRename rinomina solo i file che aggiungi e mostra prima ogni nuovo nome. Per leggere la selezione del Finder chiede una volta il permesso **Automazione** per il Finder (*Impostazioni di Sistema → Privacy e sicurezza → Automazione*).
- Workspaces usa lo stesso permesso di Accessibilità di Zones. Uno spazio di lavoro salva solo ID e nomi delle app, ID dei monitor e posizioni delle finestre, nel tuo file di impostazioni locale.

### Contribuire

Issue e pull request sono benvenute. Esegui `swift test` prima di aprire una pull request.

---

## FAQ

**Come aggancio le finestre a zone personalizzate su Mac?**  
Installa Tessellarium, consenti l'Accessibilità e tieni premuto ⇧ Shift mentre trascini una finestra. Scegli o crea un layout nell'editor (⌃⌥E = Control+Option+E).

**Esiste un'alternativa a FancyZones per macOS?**  
Sì. Tessellarium porta la stessa idea, layout di zone personalizzati con aggancio al trascinamento e zone multiple, su Mac come app nativa, gratuita e open source.

**Come divido un monitor ultrawide da 49 pollici in tre o più aree?**  
Scegli il modello *Focus centrale* o *3 / 4 colonne*, oppure disegna un tuo layout, e assegnalo al monitor dalla barra dei menu.

**In cosa è diverso da Rectangle, Magnet, Moom o Loop?**  
Sono ottimi strumenti, basati soprattutto su posizioni predefinite come metà e terzi. Tessellarium è basato sui tuoi layout di zone per ogni monitor, con editor visivo e aggancio trascina e rilascia, ciò che conta di più su schermi grandi e ultrawide.

**Funziona con più monitor?**  
Sì. Ogni display ha il suo layout e ⌃⌥←/→ (Control+Option+←/→) porta la finestra sul monitor successivo dopo l'ultima zona.

**Raccoglie dati?**  
No. Invia solo una richiesta giornaliera anonima a GitHub per conoscere l'ultima versione, e puoi disattivarla.

**Come uso le scorciatoie di Windows su un Mac?**  
Aggiungi il modello *Windows → Mac* in Keyboard Manager. Ctrl+C/V/X/Z, Home/Fine, Ctrl+frecce, Alt+Tab e Alt+F4 funzioneranno come su Windows, mentre terminali e macchine virtuali manterranno il layout Mac.

**Esiste un'alternativa più semplice e gratuita a Karabiner-Elements?**  
Per le rimappature di tutti i giorni sì. Keyboard Manager offre modelli pronti, la registrazione delle tue rimappature ed eccezioni per app in una normale finestra di impostazioni, senza file di configurazione e senza driver di sistema. Per regole molto complesse Karabiner-Elements resta lo strumento giusto.

**Posso usare una tastiera da PC con un Mac?**  
Sì. Il modello *PC keyboard on a Mac* scambia Alt e Win di sinistra perché ⌘ stia accanto alla barra spaziatrice, e Alt destro (AltGr) continua a scrivere le lettere accentate.

**Keyboard Manager registra ciò che scrivo?**  
No. Modifica gli eventi della tastiera al volo e non li salva né li invia mai. macOS chiede il Monitoraggio dell'input perché ogni app che rimappa i tasti deve vederli premere.

**Come aggiorno Tessellarium?**  
L'app controlla GitHub una volta al giorno e mostra un punto sulla sua icona nella barra dei menu quando esce una nuova versione. Fai clic su **Download** e sostituisci l'app in Applicazioni. Impostazioni e layout restano. Tutte le modifiche sono nel [changelog](../../CHANGELOG.md).

**Come trovo il puntatore del mouse su un monitor grande o ultrawide?**  
Premi Ctrl due volte. Mouse Utilities scurisce lo schermo e mostra un cerchio luminoso attorno al puntatore. Puoi anche scuotere il mouse o premere Ctrl + Option + Shift + F (tastiera PC: Ctrl + Alt + Maiusc + F).

**Come evidenzio i clic del mouse in una registrazione dello schermo o in una presentazione su Mac?**  
Attiva l'evidenziazione dei clic con Ctrl + Option + Shift + H o dal menu. Ogni clic mostra un anello colorato: giallo per il sinistro, rosa per il destro.

**L'app può mostrare le scorciatoie con i nomi dei tasti di Windows?**  
Sì. In *Settings → General → Show keys as* scegli nomi Windows (Ctrl, Alt, Win), nomi Mac (Ctrl, Option, Cmd) o simboli Mac (⌃ ⌥ ⌘).

**Come tengo una finestra sempre in primo piano su Mac?**  
Fai clic sulla finestra e premi Ctrl + Option + T (tastiera PC: Ctrl + Alt + T). Always On Top la riporta sopra le altre quando qualcosa la copre e la segna con una cornice colorata. La stessa scorciatoia la sblocca.

**Posso avere il picture-in-picture di qualsiasi finestra su macOS?**  
Sì. Premi Ctrl + Option + Shift + T su una finestra e un'anteprima dal vivo fluttuerà sopra tutto, anche sulle app a schermo intero. È solo da guardare; con un doppio clic vai all'originale. Richiede il permesso Registrazione schermo.

**Come rinomino più file insieme su Mac?**  
Seleziona i file nel Finder e premi Ctrl + Option + R (tastiera PC: Ctrl + Alt + R). PowerRename si apre con quei file; scrivi cosa cercare e con cosa sostituirlo, controlla l'anteprima e fai clic su **Rename**. **Undo** ripristina i vecchi nomi.

**Esiste PowerRename per macOS con espressioni regolari e numerazione?**  
Sì. Il PowerRename di Tessellarium supporta espressioni regolari con gruppi ($1, $2), numerazione `{n}` con inizio, passo e cifre, cambi di maiuscole e rinomina del solo nome o della sola estensione, con un'anteprima dal vivo che salta i conflitti.

**Come apro un gruppo di app con una scorciatoia su Mac?**  
Disponi le finestre e fai clic su **Save current windows as a workspace** nel menu di Tessellarium. Premi Ctrl + Option + Shift + 1 (tastiera PC: Ctrl + Alt + Shift + 1) per aprire il primo spazio: le app mancanti si avviano e ogni finestra torna nella sua zona.

**Esiste PowerToys Workspaces per macOS?**  
Sì. Il modulo Workspaces di Tessellarium salva le app insieme a monitor e zona e le ripristina con una scorciatoia (fino a nove spazi). Funziona con i layout di Zones e si adatta se manca un monitor.

---

## Licenza

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium è un progetto indipendente. Si ispira ai gestori di finestre a zone come Microsoft PowerToys FancyZones, ma non è affiliato, approvato né sponsorizzato da Microsoft. PowerToys e FancyZones sono marchi di Microsoft Corporation. macOS è un marchio di Apple Inc.*
