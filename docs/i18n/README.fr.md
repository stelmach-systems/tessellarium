<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium : zones de fenêtres personnalisées pour macOS" width="100%">

# Tessellarium

**Zones de fenêtres personnalisées pour macOS. Découpez n'importe quel écran, surtout un ultra-large de 49", selon votre propre disposition et placez-y les fenêtres d'un glissement ou d'un raccourci.**

Gratuit et open source · Swift natif · app de barre des menus · aucun pistage

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · **Français** · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Pour tous](#pour-tous) · [Pour les développeurs](#pour-les-développeurs) · [FAQ](#faq)

**Nouveau dans 1.1.0 :** ⌨️ Keyboard Manager, remappage des touches et des raccourcis avec un modèle **Windows → Mac** prêt à l'emploi. [Notes de version](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Journal des modifications](../../CHANGELOG.md)

</div>

---

## Pour tous

### Qu'est-ce que Tessellarium ?

macOS sait placer une fenêtre sur la moitié gauche ou droite de l'écran. Sur un grand écran ou un ultra-large, ce n'est pas assez : vous voulez trois, quatre ou cinq zones, une large au centre et des étroites sur les côtés. Tessellarium vous permet de dessiner ces zones une fois, puis d'y déposer vos fenêtres instantanément.

<img src="../../docs/assets/how-it-works.svg" alt="Maintenez Maj en faisant glisser une fenêtre : des zones en verre apparaissent et la fenêtre s'ancre dans la zone en surbrillance" width="100%">

### Ce que vous pouvez faire

- 🪟 **Ancrer en glissant.** Maintenez **⇧ Maj** en faisant glisser une fenêtre par sa barre de titre. Les zones apparaissent ; relâchez sur l'une d'elles et la fenêtre la remplit.
- 🧩 **Couvrir plusieurs zones.** Maintenez aussi **⌘ Commande** et balayez plusieurs zones, ou déposez la fenêtre dans l'espace entre deux zones.
- ⌨️ **Au clavier.** Déplacez, étirez et agrandissez les fenêtres sans toucher la souris.
- 🎨 **Vos propres dispositions.** Colonnes, lignes, grilles, une large zone de concentration ou un canevas entièrement libre. Déplacez et redimensionnez les zones ; les bords s'aimantent entre eux.
- 🖥️ **Une disposition par écran.** L'ultra-large a trois colonnes, l'écran du portable deux moitiés. Changez d'un clic depuis la barre des menus.
- ⌨️ **Keyboard Manager.** Réaffectez n'importe quelle touche ou raccourci, partout ou seulement dans certaines apps. Modèles prêts : **Windows → Mac** (Ctrl+C/V/X/Z, Début/Fin, Ctrl+flèches, Alt+Tab, Alt+F4, touche Windows pour Spotlight), échange Ctrl ↔ ⌘, clavier PC sur Mac et navigation dans le texte pour développeurs. Les terminaux et les machines virtuelles gardent la disposition Mac.
- 🔒 **Confidentiel.** Ne collecte rien, sans compte et garde les réglages dans un seul fichier local.
- 🌍 **Interface en anglais et en polonais**, selon la langue de macOS (modifiable dans les Réglages).
- 🔔 **Alertes de mise à jour.** Une fois par jour, l'app consulte les releases GitHub ; quand une nouvelle version sort, vous recevez une notification macOS et un bandeau dans le menu. Rien ne s'installe tout seul, et vous pouvez le désactiver dans les Réglages.

<img src="../../docs/assets/layouts.svg" alt="Modèles intégrés : centre élargi, trois colonnes, centre avec côtés divisés, quatre colonnes, grille" width="100%">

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

### Raccourcis clavier

| Raccourci | Action |
|---|---|
| ⇧ + glisser | Afficher les zones et ancrer la fenêtre |
| ⇧ ⌘ + glisser | Couvrir plusieurs zones |
| ⌃ ⌥ ← / → | Déplacer la fenêtre vers la zone précédente / suivante (puis vers l'écran suivant) |
| ⌃ ⌥ ⇧ ← / → | Étirer la fenêtre sur la zone voisine |
| ⌃ ⌥ 1 … 9 | Placer la fenêtre dans la zone 1–9 |
| ⌃ ⌥ ↩ | Remplir tout l'écran |
| ⌃ ⌥ E | Ouvrir l'éditeur de dispositions |

Les touches de glissement se changent dans *Réglages → Zones*.

---

## Pour les développeurs

### Architecture

<img src="../../docs/assets/modules.svg" alt="Architecture : app de barre des menus, registre de modules avec services partagés, module Zones et modules à venir" width="100%">

Tessellarium est une app native de barre des menus en **Swift 5.9, SwiftUI et AppKit**, construite comme un Swift Package. Elle est conçue comme une suite : chaque outil est un **module** branché sur un noyau commun (réglages, autorisations, raccourcis, kit d'interface).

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
| Tests | 71 tests unitaires et de performance |

### Confidentialité et sécurité

- Aucune analyse, aucune télémétrie. Seule connexion : une vérification quotidienne, anonyme et facultative des releases GitHub (désactivable dans les Réglages).
- Réglages dans `~/Library/Application Support/Tessellarium/settings.json`.
- L'Accessibilité sert uniquement à lire et régler la position et la taille des fenêtres.

### Contribuer

Les issues et pull requests sont les bienvenues. Lancez `swift test` avant d'ouvrir une pull request.

---

## FAQ

**Comment ancrer des fenêtres dans des zones personnalisées sur Mac ?**  
Installez Tessellarium, autorisez l'Accessibilité, puis maintenez ⇧ Maj en faisant glisser une fenêtre. Choisissez ou créez une disposition dans l'éditeur (⌃⌥E).

**Existe-t-il une alternative à FancyZones pour macOS ?**  
Oui. Tessellarium apporte la même idée, des dispositions de zones personnalisées avec ancrage au glisser et zones combinées, sur Mac sous forme d'app native, gratuite et open source.

**Comment diviser un écran ultra-large de 49 pouces en trois zones ou plus ?**  
Choisissez le modèle *Centre élargi* ou *3 / 4 colonnes*, ou dessinez votre propre disposition, puis attribuez-la à l'écran depuis la barre des menus.

**Quelle différence avec Rectangle, Magnet, Moom ou Loop ?**  
Ce sont d'excellents outils, surtout bâtis autour de positions prédéfinies comme les moitiés et les tiers. Tessellarium est bâti autour de vos propres dispositions de zones par écran, avec un éditeur visuel et l'ancrage par glisser-déposer, ce qui compte le plus sur les grands écrans et les ultra-larges.

**Fonctionne-t-il avec plusieurs écrans ?**  
Oui. Chaque écran a sa disposition, et ⌃⌥←/→ envoie la fenêtre sur l'écran suivant après la dernière zone.

**Collecte-t-il des données ?**  
Non. Il envoie seulement une requête quotidienne anonyme à GitHub pour connaître la dernière version, et vous pouvez la désactiver.

---

## Licence

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium est un projet indépendant. Il s'inspire des gestionnaires de fenêtres par zones comme Microsoft PowerToys FancyZones, mais n'est ni affilié à Microsoft, ni approuvé, ni sponsorisé par Microsoft. PowerToys et FancyZones sont des marques de Microsoft Corporation. macOS est une marque d'Apple Inc.*
