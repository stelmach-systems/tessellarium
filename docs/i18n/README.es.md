<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: zonas de ventanas personalizadas para macOS" width="100%">

# Tessellarium

**Zonas de ventanas personalizadas para macOS. Divide cualquier monitor, sobre todo uno ultrapanorámico de 49", en tu propio diseño y coloca las ventanas con un solo arrastre o atajo.**

Gratis y de código abierto · Swift nativo · app de barra de menús · sin rastreo

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · **Español** · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Para todos](#para-todos) · [Para desarrolladores](#para-desarrolladores) · [FAQ](#faq)

**Novedad en 1.1.0:** ⌨️ Keyboard Manager, reasignación de teclas y atajos con la plantilla **Windows → Mac** lista para usar. [Notas de la versión](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Registro de cambios](../../CHANGELOG.md)

</div>

---

## Para todos

### ¿Qué es Tessellarium?

macOS puede colocar una ventana en la mitad izquierda o derecha de la pantalla. En un monitor grande o ultrapanorámico eso no basta: quieres tres, cuatro o cinco áreas, una ancha en el centro y otras estrechas a los lados. Tessellarium te deja dibujar esas áreas (**zonas**) una vez y luego soltar ventanas en ellas al instante.

<img src="../../docs/assets/how-it-works.svg" alt="Mantén Shift mientras arrastras una ventana: aparecen zonas de cristal y la ventana se ajusta a la zona resaltada" width="100%">

### Lo que puedes hacer

- 🪟 **Ajustar arrastrando.** Mantén **⇧ Shift** mientras arrastras una ventana por su barra de título. Aparecen las zonas; suelta sobre una y la ventana la ocupa.
- 🧩 **Abarcar varias zonas.** Mantén también **⌘ Command** y pasa por varias zonas, o suelta la ventana en el hueco entre dos zonas.
- ⌨️ **Con el teclado.** Mueve, estira y maximiza ventanas sin tocar el ratón.
- 🎨 **Tus propios diseños.** Columnas, filas, cuadrículas, un área de enfoque ancha o un lienzo totalmente libre. Mueve y redimensiona zonas; los bordes se imantan entre sí.
- 🖥️ **Un diseño por monitor.** El ultrapanorámico tiene tres columnas y la pantalla del portátil dos mitades. Cambia desde la barra de menús con un clic.
- ⌨️ **Keyboard Manager.** Reasigna cualquier tecla o atajo, en todas partes o solo en apps concretas. Plantillas listas: **Windows → Mac** (Ctrl+C/V/X/Z, Inicio/Fin, Ctrl+flechas, Alt+Tab, Alt+F4, tecla Win para Spotlight), intercambio Ctrl ↔ ⌘, teclado de PC en un Mac y navegación de texto para desarrolladores. Los terminales y las máquinas virtuales conservan la distribución de Mac.
- 🔒 **Privado.** No recopila nada, no necesita cuenta y guarda los ajustes en un único archivo local.
- 🌍 **Interfaz en inglés y polaco**, según el idioma de macOS (se puede cambiar en Ajustes).
- 🔔 **Avisos de actualización.** Una vez al día la app consulta GitHub Releases; cuando sale una versión nueva recibes una notificación de macOS y un aviso en el menú. No se instala nada por sí solo y puedes desactivarlo en Ajustes.

<img src="../../docs/assets/layouts.svg" alt="Plantillas incluidas: enfoque central, tres columnas, centro con laterales divididos, cuatro columnas, cuadrícula" width="100%">

### Instalación

> Requisitos: macOS 14 Sonoma o posterior (Apple silicon o Intel).

Descarga el último `Tessellarium-x.y.z.zip` desde [Releases](https://github.com/stelmach-systems/tessellarium/releases), descomprímelo y arrastra **Tessellarium.app** a Aplicaciones. La app está firmada pero no notarizada por Apple, así que la primera vez haz clic derecho y elige **Abrir** (o Ajustes del Sistema → Privacidad y seguridad → **Abrir igualmente**). ¿Prefieres compilarla tú? Son dos minutos:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

En el primer arranque, permite el acceso de **Accesibilidad**: *Ajustes del Sistema → Privacidad y seguridad → Accesibilidad → Tessellarium*. macOS lo exige a cualquier app que mueva ventanas de otras apps.

### Atajos de teclado

| Atajo | Acción |
|---|---|
| ⇧ + arrastrar | Mostrar zonas y ajustar la ventana |
| ⇧ ⌘ + arrastrar | Abarcar varias zonas |
| ⌃ ⌥ ← / → | Mover la ventana a la zona anterior / siguiente (continúa en el siguiente monitor) |
| ⌃ ⌥ ⇧ ← / → | Estirar la ventana sobre la zona vecina |
| ⌃ ⌥ 1 … 9 | Poner la ventana en la zona 1–9 |
| ⌃ ⌥ ↩ | Llenar toda la pantalla |
| ⌃ ⌥ E | Abrir el editor de diseños |

Las teclas de arrastre se cambian en *Ajustes → Zones*.

---

## Para desarrolladores

### Arquitectura

<img src="../../docs/assets/modules.svg" alt="Arquitectura: app de barra de menús, registro de módulos con servicios compartidos, módulo Zones y módulos futuros" width="100%">

Tessellarium es una app nativa de barra de menús en **Swift 5.9, SwiftUI y AppKit**, creada como Swift Package. Está pensada como una suite: cada herramienta es un **módulo** que se conecta a un núcleo común (ajustes, permisos, atajos, kit de interfaz).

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

**Cómo funciona Zones**

1. Un `CGEventTap` de solo escucha observa los arrastres con el botón izquierdo. En el primer evento localiza la ventana bajo el cursor (`AXUIElementCopyElementAtPosition`) y confirma que realmente se mueve, no que se redimensiona ni que se selecciona texto.
2. Mientras se mantiene la tecla, el cursor se compara con los rectángulos de zona en caché; un `NSPanel` transparente al clic dibuja las zonas con desenfoque `NSVisualEffectView`.
3. Al soltar, la ventana se redimensiona y se mueve con `AXUIElementSetAttributeValue` (tamaño → posición → tamaño, lo que permite mover entre monitores).
4. Las zonas se guardan como fracciones (0…1) del área útil de la pantalla, así un diseño sirve para cualquier resolución. Los diseños se asignan por UUID de pantalla.

**Añadir un módulo**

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

### Compilar, probar, medir

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` firma con una identidad local estable si existe, para que el permiso de Accesibilidad sobreviva a las recompilaciones; si no, firma ad hoc. Elige una con `SIGN_IDENTITY`. `--bench` pasa 6 000 eventos de arrastre e imprime JSON.

### Rendimiento (Apple silicon, compilación release)

| Métrica | Resultado |
|---|---|
| CPU en reposo | 0 % (sin sondeo tras conceder el permiso) |
| Memoria en reposo | ≈ 30 MB |
| Detección de zona por evento de arrastre | ≈ 0,2 µs (un fotograma a 120 Hz son 8 300 µs) |
| Gestión completa de un evento | 0,003–0,03 ms |
| Redibujado de la capa al cambiar el resaltado | ≈ 1 ms |
| Fugas en el código de la app (`leaks --atExit`) | 0 |
| Pruebas | 71 pruebas unitarias y de rendimiento |

### Privacidad y seguridad

- Sin analíticas ni telemetría. La única conexión es una consulta diaria, anónima y opcional a GitHub Releases (se desactiva en Ajustes).
- Ajustes en `~/Library/Application Support/Tessellarium/settings.json`.
- La Accesibilidad solo se usa para leer y cambiar la posición y el tamaño de las ventanas.

### Contribuir

Se agradecen issues y pull requests. Ejecuta `swift test` antes de abrir un pull request.

---

## FAQ

**¿Cómo ajusto ventanas a zonas personalizadas en un Mac?**  
Instala Tessellarium, permite la Accesibilidad y mantén ⇧ Shift mientras arrastras una ventana. Elige o diseña un diseño en el editor (⌃⌥E).

**¿Hay una alternativa a FancyZones para macOS?**  
Sí. Tessellarium lleva la misma idea, diseños de zonas propios con ajuste al arrastrar y zonas combinadas, al Mac como app nativa, gratuita y de código abierto.

**¿Cómo divido un monitor ultrapanorámico de 49 pulgadas en tres o más áreas?**  
Elige la plantilla *Enfoque central* o *3 / 4 columnas*, o dibuja tu propio diseño, y asígnalo al monitor desde la barra de menús.

**¿En qué se diferencia de Rectangle, Magnet, Moom o Loop?**  
Son herramientas excelentes, centradas sobre todo en posiciones predefinidas como mitades y tercios. Tessellarium se centra en tus propios diseños de zonas por monitor, con editor visual y ajuste arrastrando y soltando, lo que más importa en pantallas grandes y ultrapanorámicas.

**¿Funciona con varios monitores?**  
Sí. Cada pantalla tiene su propio diseño, y ⌃⌥←/→ lleva la ventana al siguiente monitor después de la última zona.

**¿Recopila datos?**  
No. Solo envía una petición diaria y anónima a GitHub para conocer la última versión, y puedes desactivarla.

---

## Licencia

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium es un proyecto independiente. Se inspira en gestores de ventanas por zonas como Microsoft PowerToys FancyZones, pero no está afiliado, respaldado ni patrocinado por Microsoft. PowerToys y FancyZones son marcas comerciales de Microsoft Corporation. macOS es una marca comercial de Apple Inc.*
