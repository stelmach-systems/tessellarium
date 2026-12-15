<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: zonas de ventanas personalizadas para macOS" width="100%">

# Tessellarium

**Herramientas gratuitas al estilo de PowerToys para macOS. Zones divide cualquier monitor, sobre todo uno ultrapanorámico de 49", en tu propio diseño y coloca las ventanas con un arrastre o un atajo. Keyboard Manager reasigna teclas y lleva los atajos de Windows al Mac.**

Gratis y de código abierto · Swift nativo · app de barra de menús · sin rastreo

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · **Español** · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Para todos](#para-todos) · [Para desarrolladores](#para-desarrolladores) · [FAQ](#faq)

**Novedad en 1.1.0:** ⌨️ Keyboard Manager, reasignación de teclas y atajos con la plantilla **Windows → Mac** lista para usar. [Notas de la versión](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Registro de cambios](../../CHANGELOG.md)

</div>

---

## Para todos

### ¿Qué es Tessellarium?

macOS puede colocar una ventana en la mitad izquierda o derecha de la pantalla. En un monitor grande o ultrapanorámico eso no basta: quieres tres, cuatro o cinco áreas, una ancha en el centro y otras estrechas a los lados. Tessellarium te deja dibujar esas áreas (**zonas**) una vez y luego soltar ventanas en ellas al instante.

Tessellarium es una colección: cada herramienta es un módulo que puedes activar o desactivar. **Zones** organiza las ventanas y **Keyboard Manager** (nuevo en 1.1) cambia lo que hacen las teclas y los atajos, por ejemplo para que Ctrl+C copie como en Windows. Vienen más módulos.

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

### Keyboard Manager

Keyboard Manager cambia lo que hacen las teclas y los atajos, en todas las apps o solo en las que elijas. Está pensado para quien alterna a diario entre Windows y Mac, o usa un teclado de PC con un Mac.

**Empieza en tres pasos**

1. Abre *Settings → Keyboard Manager* y pulsa **Add** junto a una plantilla, por ejemplo **Windows → Mac**.
2. Permite la **Monitorización de entrada**: *Ajustes del Sistema → Privacidad y seguridad → Monitorización de entrada → Tessellarium*. El módulo vuelve a intentarlo solo en cuanto se concede el acceso.
3. Listo. Ctrl+C copia, Inicio salta al principio de la línea, Alt+Tab cambia de app.

| Plantilla | Qué hace |
|---|---|
| **Windows → Mac** | Ctrl+C / V / X / Z / Y / A / S / F / N / O / P / T / W funcionan como ⌘, Inicio/Fin y Ctrl+Inicio/Fin como en un PC, Ctrl+←/→ salta por palabras, Ctrl+Retroceso borra una palabra, Alt+Tab cambia de app, Alt+F4 cierra la ventana, la tecla Win sola abre Spotlight, Impr Pant y Win+Shift+S hacen capturas. Los terminales y las máquinas virtuales conservan la distribución de Mac. |
| **Swap ⌃ and ⌘** | Control y Command intercambian su lugar en todas partes, también al hacer clic. La forma más sencilla de que Ctrl funcione como en un PC. |
| **PC keyboard on a Mac** | Alt y Win izquierdas se intercambian, así ⌘ queda junto a la barra espaciadora como en un teclado de Mac. Alt derecha (AltGr) se mantiene, así que escribes tildes y la ñ como siempre. |
| **Developer: text navigation** | Solo el movimiento por el texto al estilo PC: Inicio/Fin, Ctrl+Inicio/Fin, Ctrl+flechas y Ctrl+Retroceso. Los atajos con ⌘ siguen como en Mac. |

- **Tus propias reasignaciones.** Pulsa **Custom remap**, graba la tecla o el atajo que pulsas y luego el que debe enviarse, o desactiva la tecla. Un modificador también puede hacer algo al pulsarlo solo (⌘ solo abre Spotlight), y los modificadores pueden intercambiarse en un solo lado del teclado.
- **Excepciones por app.** Cada grupo de reglas tiene las listas *Off in* y *Only in*. Los grupos más arriba tienen prioridad.
- **Conviene saber.** En los campos de contraseña macOS activa la entrada segura y oculta el teclado a todas las apps, así que ahí las reasignaciones se pausan. Bloq Mayús, fn/🌐 y Touch ID no se pueden reasignar. Las reglas se aplican a las teclas que pulsas físicamente.

### Actualizaciones

Una vez al día Tessellarium pregunta a GitHub Releases, de forma anónima, si hay una versión más nueva. Si la hay, aparece un punto en el icono de la barra de menús, el menú muestra los cambios con **Download** y **Skip this version**, y recibes una notificación de macOS por versión. Nada se descarga ni se instala solo: **Download** abre la página de la versión y tú sustituyes la app en Aplicaciones. Tus ajustes y diseños se conservan. Desactiva la comprobación diaria o la notificación, o pulsa **Check now**, en *Settings → General → Updates*.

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

Los símbolos son nombres de teclas del Mac. Esto significan y esta es la tecla equivalente en un teclado de Windows (PC):

| Símbolo | Tecla del Mac | Teclado de PC |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Con la plantilla *PC keyboard on a Mac*, Alt y Win izquierdas se intercambian, así ⌘ pasa a ser la tecla junto a la barra espaciadora.

| Atajo | Acción |
|---|---|
| ⇧ Shift + arrastrar | Mostrar zonas y ajustar la ventana |
| ⇧ ⌘ + arrastrar<br><sub>Shift + Command + arrastrar · PC: Shift + Win + arrastrar</sub> | Abarcar varias zonas |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Mover la ventana a la zona anterior / siguiente (continúa en el siguiente monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Estirar la ventana sobre la zona vecina |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Poner la ventana en la zona 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Llenar toda la pantalla |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Abrir el editor de diseños |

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
├── Modules/Zones/  models, templates, geometry, DragMonitor (CGEventTap),
│                   overlay, layout editor, settings
└── Modules/Keyboard/ rule models, templates, RemapCore (pure logic),
                    KeyboardEngine (HID CGEventTap on its own thread), settings
```

**Cómo funciona Keyboard Manager**

Un `CGEventTap` activo a nivel HID funciona en su propio hilo, así que un hilo principal ocupado nunca ralentiza la escritura. Cada evento de tecla pasa por `RemapCore`, una máquina de estados pura con pruebas unitarias: las reglas coinciden con las teclas pulsadas físicamente, una tecla reasignada se vuelve a crear con `CGEvent(keyboardEventSource:)` para que sus caracteres correspondan a la nueva tecla, y los intercambios de modificadores solo reescriben los eventos que ninguna regla reclamó. Las reglas se compilan para la app en primer plano, así que las excepciones por app no cuestan nada al escribir. En los campos de contraseña macOS activa la entrada segura y oculta las teclas a cualquier tap, por lo que la reasignación se pausa ahí.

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
- Keyboard Manager necesita **Monitorización de entrada** para ver las pulsaciones. Las cambia al vuelo y nunca guarda, registra ni envía lo que escribes.

### Contribuir

Se agradecen issues y pull requests. Ejecuta `swift test` antes de abrir un pull request.

---

## FAQ

**¿Cómo ajusto ventanas a zonas personalizadas en un Mac?**  
Instala Tessellarium, permite la Accesibilidad y mantén ⇧ Shift mientras arrastras una ventana. Elige o diseña un diseño en el editor (⌃⌥E = Control+Option+E).

**¿Hay una alternativa a FancyZones para macOS?**  
Sí. Tessellarium lleva la misma idea, diseños de zonas propios con ajuste al arrastrar y zonas combinadas, al Mac como app nativa, gratuita y de código abierto.

**¿Cómo divido un monitor ultrapanorámico de 49 pulgadas en tres o más áreas?**  
Elige la plantilla *Enfoque central* o *3 / 4 columnas*, o dibuja tu propio diseño, y asígnalo al monitor desde la barra de menús.

**¿En qué se diferencia de Rectangle, Magnet, Moom o Loop?**  
Son herramientas excelentes, centradas sobre todo en posiciones predefinidas como mitades y tercios. Tessellarium se centra en tus propios diseños de zonas por monitor, con editor visual y ajuste arrastrando y soltando, lo que más importa en pantallas grandes y ultrapanorámicas.

**¿Funciona con varios monitores?**  
Sí. Cada pantalla tiene su propio diseño, y ⌃⌥←/→ (Control+Option+←/→) lleva la ventana al siguiente monitor después de la última zona.

**¿Recopila datos?**  
No. Solo envía una petición diaria y anónima a GitHub para conocer la última versión, y puedes desactivarla.

**¿Cómo uso los atajos de teclado de Windows en un Mac?**  
Añade la plantilla *Windows → Mac* en Keyboard Manager. Ctrl+C/V/X/Z, Inicio/Fin, Ctrl+flechas, Alt+Tab y Alt+F4 funcionarán como en Windows, y los terminales y las máquinas virtuales conservarán la distribución de Mac.

**¿Hay una alternativa más sencilla y gratuita a Karabiner-Elements?**  
Para reasignar teclas a diario, sí. Keyboard Manager ofrece plantillas listas, grabación de tus propias reasignaciones y excepciones por app en una ventana de ajustes normal, sin archivos de configuración ni controlador del sistema. Para reglas muy complejas, Karabiner-Elements sigue siendo la herramienta adecuada.

**¿Puedo usar un teclado de PC con un Mac?**  
Sí. La plantilla *PC keyboard on a Mac* intercambia Alt y Win izquierdas para que ⌘ quede junto a la barra espaciadora, y Alt derecha (AltGr) sigue escribiendo caracteres especiales.

**¿Keyboard Manager registra lo que escribo?**  
No. Cambia los eventos de teclado al vuelo y nunca los guarda ni los envía. macOS pide Monitorización de entrada porque cualquier app que reasigna teclas necesita ver las pulsaciones.

**¿Cómo actualizo Tessellarium?**  
La app consulta GitHub una vez al día y muestra un punto en su icono de la barra de menús cuando hay una versión nueva. Pulsa **Download** y sustituye la app en Aplicaciones. Ajustes y diseños se conservan. Todos los cambios están en el [registro de cambios](../../CHANGELOG.md).

---

## Licencia

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium es un proyecto independiente. Se inspira en gestores de ventanas por zonas como Microsoft PowerToys FancyZones, pero no está afiliado, respaldado ni patrocinado por Microsoft. PowerToys y FancyZones son marcas comerciales de Microsoft Corporation. macOS es una marca comercial de Apple Inc.*
