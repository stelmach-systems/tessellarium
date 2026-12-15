<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium : outils gratuits dans l'esprit de PowerToys pour macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Des outils gratuits dans l'esprit de PowerToys pour macOS : zones de fenêtres pour grands écrans et ultra-larges, raccourcis Windows sur Mac, aides pour la souris, fenêtres toujours au premier plan, renommage de fichiers par lots et espaces de travail d'apps.**

Gratuit et open source · Swift natif · app de barre des menus · aucun pistage

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · **Français** · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Pour tous](#pour-tous) · [Pour les développeurs](#pour-les-développeurs) · [FAQ](#faq)

**Nouveau dans 1.5.0 :** 🗂️ Workspaces : enregistrez les apps avec lesquelles vous travaillez et la place de leurs fenêtres, puis ouvrez tout l'ensemble dans ses zones avec Ctrl + Option + Shift + 1…9. Avec lui, les six outils prévus sont là. [Notes de version](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Journal des modifications](../../CHANGELOG.md)

</div>

---

## Pour tous

### Qu'est-ce que Tessellarium ?

Tessellarium est une app gratuite et open source pour la barre des menus qui apporte **des outils dans l'esprit de PowerToys sur Mac**. Au lieu d'une app différente pour chaque petit besoin, vous avez une seule app avec plusieurs outils (modules) et n'activez que ceux dont vous avez besoin : ranger les fenêtres dans des zones, utiliser les raccourcis Windows, retrouver le pointeur, garder une fenêtre au premier plan, renommer de nombreux fichiers d'un coup et ouvrir d'un raccourci tout un ensemble d'apps, chacune à sa place.

<img src="../../docs/assets/suite.svg" alt="Modules de Tessellarium : Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename et Workspaces" width="100%">

| | Module | Ce qu'il fait | Essayer |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Découpe n'importe quel écran, surtout un ultra-large, en zones à vous et y place les fenêtres. | Faites glisser une fenêtre en maintenant **Maj** |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Réaffecte touches et raccourcis. Le modèle **Windows → Mac** fait fonctionner Ctrl+C, Ctrl+V, Alt+Tab et Début/Fin comme sur PC. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Retrouve le pointeur sur grand écran, surligne les clics, affiche un réticule. | Appuyez deux fois sur **Ctrl** |
| 📌 | **[Always On Top](#always-on-top)** | Garde une fenêtre au-dessus des autres ou fait flotter un aperçu en direct en incrustation. | Cliquez sur une fenêtre, puis **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Renomme de nombreux fichiers d'un coup : rechercher-remplacer, expressions régulières, numérotation, casse, avec aperçu et Annuler. | Sélectionnez des fichiers dans le Finder, puis **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Enregistre un ensemble d'apps et la place de leurs fenêtres, puis les rouvre toutes dans leurs zones d'un raccourci. | Menu → **Save current windows as a workspace**, puis **Ctrl + Option + Shift + 1** |

### Une app, de nombreux outils

- 🧰 **Choisissez vos outils.** Chaque module s'active ou se désactive dans les réglages, et tous vivent sous une seule icône de la barre des menus.
- 🔒 **Confidentiel.** Ne collecte rien, sans compte et garde les réglages dans un seul fichier local.
- 🌍 **Interface en anglais et en polonais**, selon la langue de macOS (modifiable dans les Réglages).
- 🔔 **Alertes de mise à jour.** Une fois par jour, l'app consulte les releases GitHub ; quand une nouvelle version sort, vous recevez une notification macOS et un bandeau dans le menu. Rien ne s'installe tout seul, et vous pouvez le désactiver dans les Réglages.

### Installation

> Configuration requise : macOS 14 Sonoma ou plus récent (Apple silicon ou Intel).

Téléchargez le dernier `Tessellarium-x.y.z.zip` dans [Releases](https://github.com/stelmach-systems/tessellarium/releases), décompressez-le et glissez **Tessellarium.app** dans Applications. L'app est signée mais pas notarisée par Apple : la première fois, faites un clic droit puis **Ouvrir** (ou Réglages Système → Confidentialité et sécurité → **Ouvrir quand même**). Vous préférez la compiler ? Deux minutes suffisent :

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

Au premier lancement, autorisez l'**Accessibilité** : *Réglages Système → Confidentialité et sécurité → Accessibilité → Tessellarium*. macOS l'exige de toute app qui déplace les fenêtres d'autres apps.

### Zones

macOS sait placer une fenêtre sur la moitié gauche ou droite de l'écran. Sur un grand écran ou un ultra-large, ce n'est pas assez : vous voulez trois, quatre ou cinq zones, une large au centre et des étroites sur les côtés. Tessellarium vous permet de dessiner ces zones une fois, puis d'y déposer vos fenêtres instantanément.

<img src="../../docs/assets/how-it-works.svg" alt="Maintenez Maj en faisant glisser une fenêtre : des zones en verre apparaissent et la fenêtre s'ancre dans la zone en surbrillance" width="100%">

- 🪟 **Ancrer en glissant.** Maintenez **⇧ Maj** en faisant glisser une fenêtre par sa barre de titre. Les zones apparaissent ; relâchez sur l'une d'elles et la fenêtre la remplit.
- 🧩 **Couvrir plusieurs zones.** Maintenez aussi **⌘ Commande** et balayez plusieurs zones, ou déposez la fenêtre dans l'espace entre deux zones.
- ⌨️ **Au clavier.** Déplacez, étirez et agrandissez les fenêtres sans toucher la souris.
- 🎨 **Vos propres dispositions.** Colonnes, lignes, grilles, une large zone de concentration ou un canevas entièrement libre. Déplacez et redimensionnez les zones ; les bords s'aimantent entre eux.
- 🖥️ **Une disposition par écran.** L'ultra-large a trois colonnes, l'écran du portable deux moitiés. Changez d'un clic depuis la barre des menus.

<img src="../../docs/assets/layouts.svg" alt="Modèles intégrés : centre élargi, trois colonnes, centre avec côtés divisés, quatre colonnes, grille" width="100%">

### Keyboard Manager

Keyboard Manager change ce que font les touches et les raccourcis, dans toutes les apps ou seulement dans celles que vous choisissez. Il s'adresse à celles et ceux qui passent chaque jour de Windows au Mac, ou qui branchent un clavier PC sur un Mac.

**Démarrer en trois étapes**

1. Ouvrez *Settings → Keyboard Manager* et cliquez sur **Add** à côté d'un modèle, par exemple **Windows → Mac**.
2. Autorisez la **Surveillance de l'entrée** : *Réglages Système → Confidentialité et sécurité → Surveillance de l'entrée → Tessellarium*. Le module réessaie tout seul dès que l'accès est accordé.
3. C'est prêt. Ctrl+C copie, Début va en début de ligne, Alt+Tab change d'app.

| Modèle | Ce qu'il fait |
|---|---|
| **Windows → Mac** | **Ctrl + n'importe quelle lettre, chiffre ou ponctuation** agit comme ⌘ Cmd, avec ou sans Maj : Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R recharger, Ctrl+L barre d'adresse, Ctrl+T/W onglets, Ctrl+Maj+T rouvrir un onglet, Ctrl+Maj+N fenêtre privée, etc. Deux exceptions : Ctrl+H et Ctrl+Q, car ⌘H masque et ⌘Q quitte une app. Ctrl+Y rétablit. Les raccourcis avec Ctrl + Option (comme ceux de Zones) ne sont pas modifiés. Début/Fin et Ctrl+Début/Fin comme sur PC, Ctrl+←/→ saute d'un mot, Ctrl+Retour arrière efface un mot, Alt+Tab change d'app, Alt+F4 ferme la fenêtre, la touche Windows seule ouvre Spotlight, Impr. écran et Win+Maj+S font des captures. Les terminaux et les machines virtuelles gardent la disposition Mac. Les groupes ajoutés auparavant reçoivent automatiquement la nouvelle règle Ctrl. |
| **Swap ⌃ and ⌘** | Control et Command échangent leur place partout, clics compris. Le moyen le plus simple pour que Ctrl fonctionne comme sur PC. |
| **PC keyboard on a Mac** | Alt et Windows de gauche échangent leur place, ⌘ se retrouve à côté de la barre d'espace comme sur un clavier Mac. Alt droit (AltGr) reste, vous tapez les caractères spéciaux comme avant. |
| **Developer: text navigation** | Uniquement les déplacements dans le texte façon PC : Début/Fin, Ctrl+Début/Fin, Ctrl+flèches et Ctrl+Retour arrière. Les raccourcis ⌘ restent ceux du Mac. |

- **Vos propres réaffectations.** Cliquez sur **Custom remap**, enregistrez la touche ou le raccourci que vous tapez puis celui à envoyer, ou désactivez la touche. Un modificateur peut aussi agir quand on le tape seul (⌘ seul ouvre Spotlight), et les modificateurs peuvent être échangés d'un seul côté du clavier.
- **Exceptions par app.** Chaque groupe de règles a des listes *Off in* et *Only in*. Les groupes placés plus haut l'emportent.
- **Bon à savoir.** Dans les champs de mot de passe, macOS active la saisie sécurisée et cache le clavier à toutes les apps, les réaffectations s'y mettent donc en pause. Verr. Maj, fn/🌐 et Touch ID ne peuvent pas être réaffectés. Les règles portent sur les touches pressées physiquement.

### Mouse Utilities

Trois petits outils pour les grands écrans ou les configurations multi-écrans, les présentations et les enregistrements d'écran. Activez-les et réglez-les dans *Settings → Mouse Utilities* ; le surlignage et le réticule ont aussi des interrupteurs dans le menu de la barre des menus.

| Outil | Ce qu'il fait | Comment le lancer |
|---|---|---|
| 🔦 **Find my mouse** | Assombrit l'écran en laissant un cercle lumineux autour du pointeur. Disparaît au clic, à la frappe d'une touche ou après 3 secondes sans mouvement. Taille du cercle et assombrissement réglables. | Appuyez deux fois sur **Ctrl**, secouez la souris ou appuyez sur **Ctrl + Option + Shift + F** (clavier PC : Ctrl + Alt + Maj + F). Au choix dans les réglages. |
| 🟡 **Click highlighter** | Un anneau coloré à chaque clic : jaune pour le bouton gauche, rose pour le droit. Couleurs et taille réglables. | **Ctrl + Option + Shift + H** (clavier PC : Ctrl + Alt + Maj + H) l'active et le désactive. |
| ➕ **Crosshairs** | Des lignes sur tous les écrans qui se croisent au pointeur. Couleur, épaisseur, opacité et écart autour du pointeur réglables. | **Ctrl + Option + Shift + P** (clavier PC : Ctrl + Alt + Maj + P) l'active et le désactive. |

Find my mouse fonctionne dès le départ (Ctrl deux fois) ; le surlignage et le réticule démarrent désactivés. Les effets laissent passer les clics, n'existent que lorsqu'ils sont affichés et ne demandent aucune autorisation en plus de l'Accessibilité.

### Always On Top

Gardez une fenêtre en vue pendant que vous travaillez ailleurs : appel vidéo, messagerie, notes, journal de compilation ou vidéo. macOS ne donne aux apps aucun moyen public d'épingler la fenêtre d'une autre app, Tessellarium propose donc deux modes.

| Mode | Ce qu'il fait | Raccourci |
|---|---|---|
| 📌 **On top** | La vraie fenêtre reste entièrement utilisable. Dès qu'une autre fenêtre passe devant, Tessellarium remet l'épinglée au premier plan (elle peut être masquée une fraction de seconde). Un cadre coloré la signale. | Cliquez sur la fenêtre, puis **Ctrl + Option + T** (clavier PC : Ctrl + Alt + T). Le même raccourci la libère. |
| 🖼️ **Live preview** | Une copie en direct et flottante de la fenêtre, en lecture seule (incrustation), par-dessus tout, même les apps en plein écran. Elle apparaît en haut à droite ; glissez pour la déplacer, redimensionnez-la à proportions fixes, bouton de fermeture au survol, double-clic pour aller à l'original. | Cliquez sur la fenêtre, puis **Ctrl + Option + Shift + T** (clavier PC : Ctrl + Alt + Maj + T). |

- Vous pouvez épingler plusieurs fenêtres. Elles sont listées dans le menu de la barre des menus avec un bouton pour les libérer, et les fenêtres fermées disparaissent d'elles-mêmes. L'autre raccourci sur une fenêtre épinglée change son mode.
- Rien n'est remis au premier plan tant que vous maintenez un bouton de la souris, donc glisser et sélectionner ne sont jamais interrompus.
- *Settings → Always On Top* : cadre activé ou non, sa couleur (violet par défaut) et son épaisseur, opacité de l'aperçu, raccourcis activés ou non.
- **Live preview** demande l'autorisation **Enregistrement de l'écran**, sollicitée à la première utilisation : *Réglages Système → Confidentialité et sécurité → Enregistrement de l'écran et de l'audio du système → Tessellarium*. **On top** n'a besoin que de l'Accessibilité.

### PowerRename

Renommez des dizaines ou des centaines de fichiers en une fois, par exemple des photos de vacances, des factures ou des exports, et voyez chaque nouveau nom avant que rien ne change.

**Trois façons de commencer**

1. Sélectionnez des fichiers dans le Finder et appuyez sur **Ctrl + Option + R** (clavier PC : Ctrl + Alt + R). La première fois, macOS demande si Tessellarium peut contrôler le Finder (il lit seulement quels fichiers sont sélectionnés).
2. Dans le Finder, clic droit → **Services** (ou **Actions rapides**) → **Rename with Tessellarium**.
3. Depuis le menu de Tessellarium → **Rename files…**, puis glissez des fichiers dans la fenêtre ou cliquez sur **Add files…**.

| Option | Ce qu'elle fait |
|---|---|
| **Search for / Replace with** | Texte simple par défaut. Activez **Regular expressions** pour utiliser des motifs et des groupes (`$1`, `$2`). **Match case** et **All occurrences** sont des interrupteurs. |
| **{n}** | Mettez `{n}` dans *Replace with* (ex. `Photo {n}`) pour numéroter les fichiers. Choisissez le début, le pas et le nombre de chiffres (001, 002…). |
| **Apply to** | Name only, Extension only ou Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case ou Sentence case. |
| **Files / Folders** | Choisissez de renommer les fichiers, les dossiers ou les deux. |

- **Aperçu en direct.** Chaque ligne montre le nom actuel et le nouveau. Les noms qui entreraient en conflit ou que macOS refuse sont signalés et ignorés : rien n'est jamais écrasé.
- **Renommage sûr et Annuler.** Chaque fichier reçoit d'abord un nom temporaire puis son nom final, donc les échanges (a → b, b → a) et les changements de casse seule (photo.JPG → photo.jpg) fonctionnent. **Undo** rétablit le dernier renommage.

### Workspaces

Enregistrez les apps d'un type de travail, par exemple un éditeur, un navigateur et une messagerie, avec l'écran et la zone de chaque fenêtre. Plus tard, un raccourci ouvre les apps manquantes et remet chaque fenêtre à sa place.

**Utilisation**

1. Placez vos fenêtres comme vous les aimez, idéalement dans des zones.
2. Dans le menu de Tessellarium, cliquez sur **Save current windows as a workspace** (ou **Save current windows** dans *Settings → Workspaces*). Pour chaque app visible, Tessellarium retient sa fenêtre au premier plan : l'écran, la ou les zones qu'elle occupe (ou sa position si elle n'est pas dans une zone) et la disposition des zones de chaque écran.
3. Ensuite, appuyez sur **Ctrl + Option + Shift + 1…9** (clavier PC : Ctrl + Alt + Maj + 1…9) ou choisissez l'espace dans le menu. Les apps fermées démarrent, les fenêtres masquées et réduites reviennent et chaque fenêtre rejoint sa zone.

- **Modifiez-le dans *Settings → Workspaces* :** renommez-le, montez-le ou descendez-le (sa place dans la liste est son numéro 1…9), **Add app…**, choisissez où va chaque app (une zone, **Custom position** ou **Where the app opens it**), **Replace with current windows** ou supprimez-le.
- **Options par espace :** **Set zone layouts** remet aussi chaque écran sur la disposition enregistrée ; **Hide other apps** masque toutes les apps qui ne font pas partie de l'espace.
- **Autres écrans ?** Si un écran enregistré manque, ses fenêtres vont sur l'écran à la même place de gauche à droite. Les raccourcis se désactivent dans *Settings → Workspaces*.

### Mises à jour

Une fois par jour, Tessellarium demande anonymement à GitHub Releases s'il existe une version plus récente. Si c'est le cas, un point apparaît sur l'icône de la barre des menus, le menu affiche les nouveautés avec **Download** et **Skip this version**, et vous recevez une notification macOS par version. Rien ne se télécharge ni ne s'installe tout seul : **Download** ouvre la page de la version et vous remplacez l'app dans Applications. Réglages et dispositions sont conservés. Désactivez la vérification quotidienne ou la notification, ou cliquez sur **Check now**, dans *Settings → General → Updates*.

### Raccourcis clavier

Les symboles sont des noms de touches Mac. Voici ce qu'ils signifient et la touche correspondante sur un clavier Windows (PC) :

| Symbole | Touche Mac | Clavier PC |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Avec le modèle *PC keyboard on a Mac*, Alt et Windows de gauche échangent leur place : ⌘ devient la touche à côté de la barre d'espace.

Dans l'app, vous choisissez comment écrire les raccourcis : *Settings → General → Show keys as* → **noms Mac** (Ctrl + Option + Shift + H, par défaut), **noms Windows** (Ctrl + Alt + Shift + H) ou **symboles Mac** (⌃⌥⇧H).

| Raccourci | Action |
|---|---|
| ⇧ Shift + glisser | Afficher les zones et ancrer la fenêtre |
| ⇧ ⌘ + glisser<br><sub>Shift + Command + glisser · PC: Shift + Win + glisser</sub> | Couvrir plusieurs zones |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Déplacer la fenêtre vers la zone précédente / suivante (puis vers l'écran suivant) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Étirer la fenêtre sur la zone voisine |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Placer la fenêtre dans la zone 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Remplir tout l'écran |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Ouvrir l'éditeur de dispositions |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Retrouver la souris (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Activer / désactiver le surlignage des clics |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Activer / désactiver le réticule |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Épingler / libérer au premier plan la fenêtre cliquée (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Aperçu en direct de la fenêtre par-dessus tout |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Renommer les fichiers sélectionnés dans le Finder (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Ouvrir l'espace de travail 1…9 (Workspaces) |

Les touches de glissement se changent dans *Réglages → Zones*.

---

## Pour les développeurs

### Architecture

<img src="../../docs/assets/modules.svg" alt="Architecture : app de barre des menus, registre de modules avec services partagés, modules Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename et Workspaces, et modules à venir" width="100%">

Tessellarium est une app native de barre des menus en **Swift 5.9, SwiftUI et AppKit**, construite comme un Swift Package. Elle est conçue comme une suite : chaque outil est un **module** branché sur un noyau commun (réglages, autorisations, raccourcis, kit d'interface).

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

**Fonctionnement de Keyboard Manager**

Un `CGEventTap` actif au niveau HID tourne sur son propre thread, si bien qu'un thread principal occupé ne ralentit jamais la frappe. Chaque événement clavier passe par `RemapCore`, une machine à états pure couverte par des tests unitaires : les règles correspondent aux touches pressées physiquement, une touche réaffectée est recréée avec `CGEvent(keyboardEventSource:)` pour que ses caractères correspondent à la nouvelle touche, et les échanges de modificateurs ne réécrivent que les événements qu'aucune règle n'a pris. Les règles sont compilées pour l'app au premier plan, les exceptions par app ne coûtent donc rien pendant la frappe. Dans les champs de mot de passe, macOS active la saisie sécurisée et cache les touches à tout tap, la réaffectation y est donc suspendue.

**Fonctionnement de Mouse Utilities**

Des moniteurs `NSEvent` surveillent la souris et les touches de modification uniquement quand un outil en a besoin. `MouseLogic`, une logique pure couverte par des tests unitaires, détecte le double appui sur Ctrl et la secousse de la souris et calcule les lignes du réticule. Chaque effet est un `NSPanel` sans bordure qui laisse passer les clics (`ignoresMouseEvents`), un par écran, et n'existe que pendant qu'il est visible : au repos, rien n'est dessiné.

**Fonctionnement d'Always On Top**

macOS ne fournit aux apps aucune API publique pour changer le niveau des fenêtres d'autres apps. **On top** remet donc la vraie fenêtre au premier plan avec `AXRaise` chaque fois qu'une autre app s'active ou qu'une fenêtre passe devant, avec une vérification de sécurité chaque seconde, et se met en pause tant qu'un bouton de la souris est enfoncé. Le cadre est un `NSPanel` qui laisse passer les clics, juste au-dessus de la fenêtre. **Live preview** diffuse cette seule fenêtre avec ScreenCaptureKit (`SCStream`, 30 i/s) dans un panneau flottant sans bordure présent sur tous les Spaces, y compris en plein écran. Les épinglages sont identifiés par `CGWindowID`, les fenêtres fermées sont donc retirées automatiquement.

**Fonctionnement de PowerRename**

`RenameEngine`, une logique pure couverte par des tests unitaires, calcule chaque nouveau nom (rechercher-remplacer ou `NSRegularExpression`, compteur `{n}`, casse, séparation nom/extension) et vérifie les conflits par dossier. L'application se fait en deux phases : chaque élément prend d'abord un nom temporaire caché puis son nom final, en commençant par les chemins les plus profonds pour que renommer un dossier ne casse pas les chemins qu'il contient ; en cas d'échec, l'élément reprend son nom. La sélection du Finder arrive par un petit Apple Event (autorisation Automatisation) et le service est déclaré dans `Info.plist` (`NSServices`).

**Fonctionnement de Workspaces**

À l'enregistrement, Tessellarium lit via l'API d'accessibilité la fenêtre standard au premier plan de chaque app ouverte et transforme son cadre en placement : les zones de la disposition Zones actuelle qu'elle occupe, ou une position relative à la zone visible de l'écran. `WorkspacePlanner`, logique pure couverte par des tests unitaires, fait cette correspondance et choisit l'écran cible (ID enregistré, sinon le même rang de gauche à droite, sinon le premier). `WorkspaceRunner` lance les apps manquantes avec `NSWorkspace`, les affiche, attend jusqu'à 10 secondes une fenêtre, la sort du Dock et fixe son cadre avec `AXUIElement`, comme Zones aimante une fenêtre. Les espaces sont stockés dans le même JSON de réglages que le reste.

**Fonctionnement de Zones**

1. Un `CGEventTap` en écoute seule surveille les glissements du bouton gauche. Au premier événement, il trouve la fenêtre sous le curseur (`AXUIElementCopyElementAtPosition`) et vérifie qu'elle se déplace vraiment, sans redimensionnement ni sélection de texte.
2. Tant que la touche est maintenue, le curseur est testé contre les rectangles de zones en cache ; un `NSPanel` transparent aux clics dessine les zones avec le flou `NSVisualEffectView`.
3. Au relâchement, la fenêtre est redimensionnée et déplacée via `AXUIElementSetAttributeValue` (taille → position → taille, ce qui gère les passages d'un écran à l'autre).
4. Les zones sont enregistrées en fractions (0…1) de la surface utile de l'écran, donc une disposition convient à toute résolution. Les dispositions sont associées à l'UUID de chaque écran.

**Ajouter un module**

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

### Compiler, tester, mesurer

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` signe avec une identité locale stable si elle existe, pour que l'autorisation d'Accessibilité survive aux recompilations ; sinon il signe en ad hoc. Choisissez-la avec `SIGN_IDENTITY`. `--bench` envoie 6 000 événements de glissement et affiche du JSON.

### Performances (Apple silicon, build release)

| Mesure | Résultat |
|---|---|
| CPU au repos | 0 % (aucune interrogation une fois l'autorisation accordée) |
| Mémoire au repos | ≈ 30 Mo |
| Détection de zone par événement de glissement | ≈ 0,2 µs (une image à 120 Hz dure 8 300 µs) |
| Traitement complet d'un événement | 0,003–0,03 ms |
| Redessin de la surcouche au changement de surbrillance | ≈ 1 ms |
| Fuites dans le code de l'app (`leaks --atExit`) | 0 |
| Tests | 115 tests unitaires et de performance |

### Confidentialité et sécurité

- Aucune analyse, aucune télémétrie. Seule connexion : une vérification quotidienne, anonyme et facultative des releases GitHub (désactivable dans les Réglages).
- Réglages dans `~/Library/Application Support/Tessellarium/settings.json`.
- L'Accessibilité sert uniquement à lire et régler la position et la taille des fenêtres.
- Keyboard Manager a besoin de la **Surveillance de l'entrée** pour voir les frappes. Il les modifie au passage et n'enregistre, ne journalise ni n'envoie jamais ce que vous tapez.
- Mouse Utilities ne demande aucune autorisation supplémentaire. Ses effets laissent passer les clics, ne s'affichent que sur votre écran et n'enregistrent rien.
- Always On Top : l'aperçu en direct utilise l'Enregistrement de l'écran uniquement pour afficher sur votre écran la fenêtre choisie. Rien n'est enregistré ni envoyé. Le mode **On top** n'a besoin que de l'Accessibilité.
- PowerRename ne renomme que les fichiers que vous ajoutez et montre d'abord chaque nouveau nom. Pour lire la sélection du Finder, il demande une fois l'autorisation **Automatisation** pour le Finder (*Réglages Système → Confidentialité et sécurité → Automatisation*).
- Workspaces utilise la même autorisation d'accessibilité que Zones. Un espace de travail ne stocke que les identifiants et noms des apps, les identifiants des écrans et les positions des fenêtres, dans votre fichier de réglages local.

### Contribuer

Les issues et pull requests sont les bienvenues. Lancez `swift test` avant d'ouvrir une pull request.

---

## FAQ

**Comment ancrer des fenêtres dans des zones personnalisées sur Mac ?**  
Installez Tessellarium, autorisez l'Accessibilité, puis maintenez ⇧ Maj en faisant glisser une fenêtre. Choisissez ou créez une disposition dans l'éditeur (⌃⌥E = Control+Option+E).

**Existe-t-il une alternative à FancyZones pour macOS ?**  
Oui. Tessellarium apporte la même idée, des dispositions de zones personnalisées avec ancrage au glisser et zones combinées, sur Mac sous forme d'app native, gratuite et open source.

**Comment diviser un écran ultra-large de 49 pouces en trois zones ou plus ?**  
Choisissez le modèle *Centre élargi* ou *3 / 4 colonnes*, ou dessinez votre propre disposition, puis attribuez-la à l'écran depuis la barre des menus.

**Quelle différence avec Rectangle, Magnet, Moom ou Loop ?**  
Ce sont d'excellents outils, surtout bâtis autour de positions prédéfinies comme les moitiés et les tiers. Tessellarium est bâti autour de vos propres dispositions de zones par écran, avec un éditeur visuel et l'ancrage par glisser-déposer, ce qui compte le plus sur les grands écrans et les ultra-larges.

**Fonctionne-t-il avec plusieurs écrans ?**  
Oui. Chaque écran a sa disposition, et ⌃⌥←/→ (Control+Option+←/→) envoie la fenêtre sur l'écran suivant après la dernière zone.

**Collecte-t-il des données ?**  
Non. Il envoie seulement une requête quotidienne anonyme à GitHub pour connaître la dernière version, et vous pouvez la désactiver.

**Comment utiliser les raccourcis clavier de Windows sur un Mac ?**  
Ajoutez le modèle *Windows → Mac* dans Keyboard Manager. Ctrl+C/V/X/Z, Début/Fin, Ctrl+flèches, Alt+Tab et Alt+F4 fonctionnent alors comme sous Windows, tandis que les terminaux et les machines virtuelles gardent la disposition Mac.

**Existe-t-il une alternative plus simple et gratuite à Karabiner-Elements ?**  
Pour les réaffectations du quotidien, oui. Keyboard Manager propose des modèles prêts, l'enregistrement de vos propres réaffectations et des exceptions par app dans une fenêtre de réglages classique, sans fichier de configuration ni pilote système. Pour des règles très complexes, Karabiner-Elements reste l'outil adapté.

**Puis-je utiliser un clavier PC avec un Mac ?**  
Oui. Le modèle *PC keyboard on a Mac* échange Alt et Windows de gauche pour que ⌘ soit à côté de la barre d'espace, et Alt droit (AltGr) continue de taper les caractères spéciaux.

**Keyboard Manager enregistre-t-il ce que je tape ?**  
Non. Il modifie les événements clavier au passage et ne les enregistre ni ne les envoie jamais. macOS demande la Surveillance de l'entrée parce que toute app de réaffectation doit voir les frappes.

**Comment mettre à jour Tessellarium ?**  
L'app interroge GitHub une fois par jour et affiche un point sur son icône de la barre des menus quand une nouvelle version sort. Cliquez sur **Download** puis remplacez l'app dans Applications. Réglages et dispositions sont conservés. Toutes les modifications figurent dans le [journal des modifications](../../CHANGELOG.md).

**Comment retrouver le pointeur de la souris sur un grand écran ou un ultra-large ?**  
Appuyez deux fois sur Ctrl. Mouse Utilities assombrit l'écran et affiche un cercle lumineux autour du pointeur. Vous pouvez aussi secouer la souris ou appuyer sur Ctrl + Option + Shift + F (clavier PC : Ctrl + Alt + Maj + F).

**Comment mettre en évidence les clics de souris pour un enregistrement d'écran ou une présentation sur Mac ?**  
Activez le surlignage des clics avec Ctrl + Option + Shift + H ou depuis le menu. Chaque clic affiche un anneau coloré : jaune pour le gauche, rose pour le droit.

**L'app peut-elle afficher les raccourcis avec les noms de touches Windows ?**  
Oui. Dans *Settings → General → Show keys as*, choisissez noms Windows (Ctrl, Alt, Win), noms Mac (Ctrl, Option, Cmd) ou symboles Mac (⌃ ⌥ ⌘).

**Comment garder une fenêtre toujours au premier plan sur Mac ?**  
Cliquez sur la fenêtre et appuyez sur Ctrl + Option + T (clavier PC : Ctrl + Alt + T). Always On Top la remet au-dessus des autres dès que quelque chose la recouvre et la signale par un cadre coloré. Le même raccourci la libère.

**Peut-on avoir une incrustation (picture in picture) de n'importe quelle fenêtre sur macOS ?**  
Oui. Appuyez sur Ctrl + Option + Shift + T sur une fenêtre et un aperçu en direct flottera par-dessus tout, même les apps en plein écran. Il est en lecture seule ; un double-clic mène à l'original. Il faut l'autorisation Enregistrement de l'écran.

**Comment renommer plusieurs fichiers à la fois sur Mac ?**  
Sélectionnez les fichiers dans le Finder et appuyez sur Ctrl + Option + R (clavier PC : Ctrl + Alt + R). PowerRename s'ouvre avec ces fichiers ; indiquez quoi chercher et par quoi le remplacer, vérifiez l'aperçu et cliquez sur **Rename**. **Undo** remet les anciens noms.

**Existe-t-il un PowerRename pour macOS avec expressions régulières et numérotation ?**  
Oui. Le PowerRename de Tessellarium gère les expressions régulières avec groupes ($1, $2), la numérotation `{n}` avec début, pas et chiffres, les changements de casse et le renommage du nom seul ou de l'extension seule, avec un aperçu en direct qui ignore les conflits.

**Comment ouvrir un ensemble d'apps avec un raccourci sur Mac ?**  
Placez les fenêtres puis cliquez sur **Save current windows as a workspace** dans le menu de Tessellarium. Appuyez sur Ctrl + Option + Shift + 1 (clavier PC : Ctrl + Alt + Maj + 1) pour ouvrir le premier espace : les apps manquantes démarrent et chaque fenêtre retrouve sa zone.

**Existe-t-il un PowerToys Workspaces pour macOS ?**  
Oui. Le module Workspaces de Tessellarium enregistre les apps avec leur écran et leur zone et les restaure d'un raccourci (jusqu'à neuf espaces). Il fonctionne avec les dispositions de Zones et s'adapte quand un écran manque.

---

## Licence

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium est un projet indépendant. Il s'inspire des gestionnaires de fenêtres par zones comme Microsoft PowerToys FancyZones, mais n'est ni affilié à Microsoft, ni approuvé, ni sponsorisé par Microsoft. PowerToys et FancyZones sont des marques de Microsoft Corporation. macOS est une marque d'Apple Inc.*
