<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: herramientas gratuitas al estilo de PowerToys para macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Herramientas gratuitas al estilo de PowerToys para macOS: zonas de ventanas para monitores grandes y ultrapanorámicos, atajos de Windows en el Mac, ayudas para el ratón, ventanas siempre encima, renombrado de archivos en lote y espacios de trabajo de apps.**

Gratis y de código abierto · Swift nativo · app de barra de menús · sin rastreo

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · **Español** · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Para todos](#para-todos) · [Para desarrolladores](#para-desarrolladores) · [FAQ](#faq)

**Novedad en 1.5.0:** 🗂️ Workspaces: guarda las apps con las que trabajas y dónde están sus ventanas, y abre todo el conjunto en sus zonas con Ctrl + Option + Shift + 1…9. Con él ya están las seis herramientas previstas. [Notas de la versión](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Registro de cambios](../../CHANGELOG.md)

</div>

---

## Para todos

### ¿Qué es Tessellarium?

Tessellarium es una app gratuita y de código abierto para la barra de menús que lleva **herramientas al estilo de PowerToys al Mac**. En vez de una app distinta para cada pequeño arreglo, tienes una sola con varias herramientas (módulos) y activas solo las que necesitas: ordenar ventanas en zonas, usar atajos de Windows, encontrar el puntero, mantener una ventana encima, renombrar muchos archivos a la vez y abrir con un atajo todo un conjunto de apps, cada una en su sitio.

<img src="../../docs/assets/suite.svg" alt="Módulos de Tessellarium: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename y Workspaces" width="100%">

| | Módulo | Qué hace | Pruébalo |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Divide cualquier monitor, sobre todo uno ultrapanorámico, en tus propias zonas y coloca las ventanas en ellas. | Arrastra una ventana con **Mayús** pulsado |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Reasigna teclas y atajos. La plantilla **Windows → Mac** hace que Ctrl+C, Ctrl+V, Alt+Tab e Inicio/Fin funcionen como en un PC. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Encuentra el puntero en pantallas grandes, resalta los clics, muestra una cruz. | Pulsa **Ctrl** dos veces |
| 📌 | **[Always On Top](#always-on-top)** | Mantiene una ventana sobre las demás o hace flotar una vista previa en vivo, tipo imagen en imagen. | Haz clic en una ventana y pulsa **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Renombra muchos archivos a la vez: buscar y reemplazar, expresiones regulares, numeración, mayúsculas, con vista previa y Deshacer. | Selecciona archivos en el Finder y pulsa **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Guarda un conjunto de apps y dónde están sus ventanas, y las abre todas en sus zonas con un atajo. | Menú → **Save current windows as a workspace**, luego **Ctrl + Option + Shift + 1** |

### Una app, muchas herramientas

- 🧰 **Elige tus herramientas.** Cada módulo se activa o desactiva en los ajustes, y todos viven bajo un solo icono de la barra de menús.
- 🔒 **Privado.** No recopila nada, no necesita cuenta y guarda los ajustes en un único archivo local.
- 🌍 **Interfaz en inglés y polaco**, según el idioma de macOS (se puede cambiar en Ajustes).
- 🔔 **Avisos de actualización.** Una vez al día la app consulta GitHub Releases; cuando sale una versión nueva recibes una notificación de macOS y un aviso en el menú. No se instala nada por sí solo y puedes desactivarlo en Ajustes.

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

### Zones

macOS puede colocar una ventana en la mitad izquierda o derecha de la pantalla. En un monitor grande o ultrapanorámico eso no basta: quieres tres, cuatro o cinco áreas, una ancha en el centro y otras estrechas a los lados. Tessellarium te deja dibujar esas áreas (**zonas**) una vez y luego soltar ventanas en ellas al instante.

<img src="../../docs/assets/how-it-works.svg" alt="Mantén Shift mientras arrastras una ventana: aparecen zonas de cristal y la ventana se ajusta a la zona resaltada" width="100%">

- 🪟 **Ajustar arrastrando.** Mantén **⇧ Shift** mientras arrastras una ventana por su barra de título. Aparecen las zonas; suelta sobre una y la ventana la ocupa.
- 🧩 **Abarcar varias zonas.** Mantén también **⌘ Command** y pasa por varias zonas, o suelta la ventana en el hueco entre dos zonas.
- ⌨️ **Con el teclado.** Mueve, estira y maximiza ventanas sin tocar el ratón.
- 🎨 **Tus propios diseños.** Columnas, filas, cuadrículas, un área de enfoque ancha o un lienzo totalmente libre. Mueve y redimensiona zonas; los bordes se imantan entre sí.
- 🖥️ **Un diseño por monitor.** El ultrapanorámico tiene tres columnas y la pantalla del portátil dos mitades. Cambia desde la barra de menús con un clic.

<img src="../../docs/assets/layouts.svg" alt="Plantillas incluidas: enfoque central, tres columnas, centro con laterales divididos, cuatro columnas, cuadrícula" width="100%">

### Keyboard Manager

Keyboard Manager cambia lo que hacen las teclas y los atajos, en todas las apps o solo en las que elijas. Está pensado para quien alterna a diario entre Windows y Mac, o usa un teclado de PC con un Mac.

**Empieza en tres pasos**

1. Abre *Settings → Keyboard Manager* y pulsa **Add** junto a una plantilla, por ejemplo **Windows → Mac**.
2. Permite la **Monitorización de entrada**: *Ajustes del Sistema → Privacidad y seguridad → Monitorización de entrada → Tessellarium*. El módulo vuelve a intentarlo solo en cuanto se concede el acceso.
3. Listo. Ctrl+C copia, Inicio salta al principio de la línea, Alt+Tab cambia de app.

| Plantilla | Qué hace |
|---|---|
| **Windows → Mac** | **Ctrl + cualquier letra, número o signo de puntuación** funciona como ⌘ Cmd, con o sin Mayús: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R recargar, Ctrl+L barra de direcciones, Ctrl+T/W pestañas, Ctrl+Mayús+T reabrir pestaña, Ctrl+Mayús+N ventana privada, etc. Dos excepciones: Ctrl+H y Ctrl+Q, porque ⌘H oculta y ⌘Q cierra una app. Ctrl+Y rehace. Los atajos con Ctrl + Option (como los de Zones) no se tocan. Inicio/Fin y Ctrl+Inicio/Fin como en un PC, Ctrl+←/→ salta por palabras, Ctrl+Retroceso borra una palabra, Alt+Tab cambia de app, Alt+F4 cierra la ventana, la tecla Win sola abre Spotlight, Impr Pant y Win+Shift+S hacen capturas. Los terminales y las máquinas virtuales conservan la distribución de Mac. Los grupos añadidos antes reciben la nueva regla de Ctrl automáticamente. |
| **Swap ⌃ and ⌘** | Control y Command intercambian su lugar en todas partes, también al hacer clic. La forma más sencilla de que Ctrl funcione como en un PC. |
| **PC keyboard on a Mac** | Alt y Win izquierdas se intercambian, así ⌘ queda junto a la barra espaciadora como en un teclado de Mac. Alt derecha (AltGr) se mantiene, así que escribes tildes y la ñ como siempre. |
| **Developer: text navigation** | Solo el movimiento por el texto al estilo PC: Inicio/Fin, Ctrl+Inicio/Fin, Ctrl+flechas y Ctrl+Retroceso. Los atajos con ⌘ siguen como en Mac. |

- **Tus propias reasignaciones.** Pulsa **Custom remap**, graba la tecla o el atajo que pulsas y luego el que debe enviarse, o desactiva la tecla. Un modificador también puede hacer algo al pulsarlo solo (⌘ solo abre Spotlight), y los modificadores pueden intercambiarse en un solo lado del teclado.
- **Excepciones por app.** Cada grupo de reglas tiene las listas *Off in* y *Only in*. Los grupos más arriba tienen prioridad.
- **Conviene saber.** En los campos de contraseña macOS activa la entrada segura y oculta el teclado a todas las apps, así que ahí las reasignaciones se pausan. Bloq Mayús, fn/🌐 y Touch ID no se pueden reasignar. Las reglas se aplican a las teclas que pulsas físicamente.

### Mouse Utilities

Tres pequeñas ayudas para monitores grandes o múltiples, presentaciones y grabaciones de pantalla. Actívalas y ajústalas en *Settings → Mouse Utilities*; el resaltado y la cruz también tienen interruptores en el menú de la barra de menús.

| Herramienta | Qué hace | Cómo se activa |
|---|---|---|
| 🔦 **Find my mouse** | Oscurece la pantalla y deja un círculo brillante alrededor del puntero. Desaparece con un clic, una tecla o tras 3 segundos sin movimiento. El tamaño del círculo y el oscurecimiento se pueden ajustar. | Pulsa **Ctrl** dos veces, agita el ratón o pulsa **Ctrl + Option + Shift + F** (teclado de PC: Ctrl + Alt + Mayús + F). Se elige en los ajustes. |
| 🟡 **Click highlighter** | Un anillo de color en cada clic: amarillo para el botón izquierdo, rosa para el derecho. Colores y tamaño ajustables. | **Ctrl + Option + Shift + H** (teclado de PC: Ctrl + Alt + Mayús + H) lo activa y desactiva. |
| ➕ **Crosshairs** | Líneas que cruzan todas las pantallas y se juntan en el puntero. Color, grosor, opacidad y hueco alrededor del puntero ajustables. | **Ctrl + Option + Shift + P** (teclado de PC: Ctrl + Alt + Mayús + P) lo activa y desactiva. |

Find my mouse funciona desde el principio (Ctrl dos veces); el resaltado y la cruz empiezan desactivados. Los efectos dejan pasar los clics, solo existen mientras se ven y no necesitan más permiso que Accesibilidad.

### Always On Top

Mantén una ventana a la vista mientras trabajas en otras: una videollamada, un chat, notas, un registro de compilación o un vídeo. macOS no ofrece a las apps una forma pública de fijar la ventana de otra app, así que Tessellarium tiene dos modos.

| Modo | Qué hace | Atajo |
|---|---|---|
| 📌 **On top** | La ventana real sigue siendo totalmente usable. Cada vez que otra ventana pasa al frente, Tessellarium vuelve a subir la fijada (puede quedar tapada una fracción de segundo). Un marco de color la señala. | Haz clic en la ventana y pulsa **Ctrl + Option + T** (teclado de PC: Ctrl + Alt + T). El mismo atajo la suelta. |
| 🖼️ **Live preview** | Una copia en vivo y flotante de la ventana, solo para ver (imagen en imagen), sobre todo, incluso apps a pantalla completa. Aparece arriba a la derecha; arrástrala para moverla, cambia su tamaño con proporción fija, botón de cerrar al pasar el ratón, doble clic para ir a la original. | Haz clic en la ventana y pulsa **Ctrl + Option + Shift + T** (teclado de PC: Ctrl + Alt + Mayús + T). |

- Puedes fijar varias ventanas. Aparecen en el menú de la barra de menús con un botón para soltarlas, y las ventanas cerradas desaparecen solas. El otro atajo sobre una ventana fijada cambia su modo.
- Mientras mantienes pulsado un botón del ratón no se sube nada, así que arrastrar y seleccionar nunca se interrumpe.
- *Settings → Always On Top*: marco sí o no, su color (violeta por defecto) y grosor, opacidad de la vista previa, atajos sí o no.
- **Live preview** necesita el permiso de **Grabación de pantalla**, que se pide la primera vez: *Ajustes del Sistema → Privacidad y seguridad → Grabación de pantalla y audio del sistema → Tessellarium*. **On top** solo necesita Accesibilidad.

### PowerRename

Renombra decenas o cientos de archivos de una vez, por ejemplo fotos de vacaciones, facturas o exportaciones, y ve cada nombre nuevo antes de que cambie nada.

**Tres formas de empezar**

1. Selecciona archivos en el Finder y pulsa **Ctrl + Option + R** (teclado de PC: Ctrl + Alt + R). La primera vez, macOS pregunta si Tessellarium puede controlar el Finder (solo lee qué archivos están seleccionados).
2. En el Finder, clic derecho → **Servicios** (o **Acciones rápidas**) → **Rename with Tessellarium**.
3. Desde el menú de Tessellarium → **Rename files…**, luego arrastra archivos a la ventana o pulsa **Add files…**.

| Opción | Qué hace |
|---|---|
| **Search for / Replace with** | Texto normal por defecto. Activa **Regular expressions** para usar patrones y grupos (`$1`, `$2`). **Match case** y **All occurrences** son interruptores. |
| **{n}** | Pon `{n}` en *Replace with* (p. ej. `Foto {n}`) para numerar los archivos. Elige el inicio, el paso y las cifras (001, 002…). |
| **Apply to** | Name only, Extension only o Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case o Sentence case. |
| **Files / Folders** | Elige si se renombran archivos, carpetas o ambos. |

- **Vista previa en vivo.** Cada fila muestra el nombre actual y el nuevo. Los nombres que chocarían o que macOS no acepta se marcan y se omiten, así que nunca se sobrescribe nada.
- **Renombrado seguro y Deshacer.** Cada archivo recibe primero un nombre temporal y luego el definitivo, así funcionan los intercambios (a → b, b → a) y los cambios solo de mayúsculas (foto.JPG → foto.jpg). **Undo** restaura el último renombrado.

### Workspaces

Guarda las apps de un tipo de trabajo, por ejemplo un editor, un navegador y un chat, junto con el monitor y la zona de cada ventana. Después, un atajo abre las apps que falten y devuelve cada ventana a su sitio.

**Cómo se usa**

1. Coloca las ventanas como te gusten, mejor en zonas.
2. En el menú de Tessellarium pulsa **Save current windows as a workspace** (o **Save current windows** en *Settings → Workspaces*). De cada app visible Tessellarium recuerda su ventana delantera: el monitor, la zona o zonas que ocupa (o su posición si no está en una zona) y la distribución de zonas de cada monitor.
3. Más tarde pulsa **Ctrl + Option + Shift + 1…9** (teclado de PC: Ctrl + Alt + Shift + 1…9) o elige el espacio en el menú. Las apps que no estén abiertas se inician, las ventanas ocultas y minimizadas vuelven y cada ventana va a su zona.

- **Edítalo en *Settings → Workspaces*:** cámbiale el nombre, súbelo o bájalo (su lugar en la lista es su número 1…9), **Add app…**, elige dónde va cada app (una zona, **Custom position** o **Where the app opens it**), **Replace with current windows** o elimínalo.
- **Opciones de cada espacio:** **Set zone layouts** también cambia cada monitor a la distribución guardada; **Hide other apps** oculta todas las apps que no forman parte del espacio.
- **¿Otros monitores?** Si falta un monitor guardado, sus ventanas van al monitor en la misma posición de izquierda a derecha. Los atajos se pueden desactivar en *Settings → Workspaces*.

### Actualizaciones

Una vez al día Tessellarium pregunta a GitHub Releases, de forma anónima, si hay una versión más nueva. Si la hay, aparece un punto en el icono de la barra de menús, el menú muestra los cambios con **Download** y **Skip this version**, y recibes una notificación de macOS por versión. Nada se descarga ni se instala solo: **Download** abre la página de la versión y tú sustituyes la app en Aplicaciones. Tus ajustes y diseños se conservan. Desactiva la comprobación diaria o la notificación, o pulsa **Check now**, en *Settings → General → Updates*.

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

En la app eliges cómo se escriben los atajos: *Settings → General → Show keys as* → **nombres de Mac** (Ctrl + Option + Shift + H, por defecto), **nombres de Windows** (Ctrl + Alt + Shift + H) o **símbolos de Mac** (⌃⌥⇧H).

| Atajo | Acción |
|---|---|
| ⇧ Shift + arrastrar | Mostrar zonas y ajustar la ventana |
| ⇧ ⌘ + arrastrar<br><sub>Shift + Command + arrastrar · PC: Shift + Win + arrastrar</sub> | Abarcar varias zonas |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Mover la ventana a la zona anterior / siguiente (continúa en el siguiente monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Estirar la ventana sobre la zona vecina |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Poner la ventana en la zona 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Llenar toda la pantalla |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Abrir el editor de diseños |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Encontrar el ratón (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Activar / desactivar el resaltado de clics |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Activar / desactivar la cruz |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Fijar / soltar encima la ventana pulsada (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Vista previa en vivo de la ventana sobre todo |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Renombrar los archivos seleccionados en el Finder (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Abrir el espacio de trabajo 1…9 (Workspaces) |

Las teclas de arrastre se cambian en *Ajustes → Zones*.

---

## Para desarrolladores

### Arquitectura

<img src="../../docs/assets/modules.svg" alt="Arquitectura: app de barra de menús, registro de módulos con servicios compartidos, módulos Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename y Workspaces, y módulos futuros" width="100%">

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

**Cómo funciona Keyboard Manager**

Un `CGEventTap` activo a nivel HID funciona en su propio hilo, así que un hilo principal ocupado nunca ralentiza la escritura. Cada evento de tecla pasa por `RemapCore`, una máquina de estados pura con pruebas unitarias: las reglas coinciden con las teclas pulsadas físicamente, una tecla reasignada se vuelve a crear con `CGEvent(keyboardEventSource:)` para que sus caracteres correspondan a la nueva tecla, y los intercambios de modificadores solo reescriben los eventos que ninguna regla reclamó. Las reglas se compilan para la app en primer plano, así que las excepciones por app no cuestan nada al escribir. En los campos de contraseña macOS activa la entrada segura y oculta las teclas a cualquier tap, por lo que la reasignación se pausa ahí.

**Cómo funciona Mouse Utilities**

Los monitores de `NSEvent` vigilan el ratón y las teclas modificadoras solo mientras una herramienta los necesita. `MouseLogic`, lógica pura con pruebas unitarias, detecta la doble pulsación de Ctrl y la sacudida del ratón y calcula las líneas de la cruz. Cada efecto es un `NSPanel` sin bordes que deja pasar los clics (`ignoresMouseEvents`), uno por pantalla, y solo existe mientras se ve, así que en reposo no se dibuja nada.

**Cómo funciona Always On Top**

macOS no da a las apps una API pública para cambiar el nivel de las ventanas de otras apps. Por eso **On top** vuelve a subir la ventana real con `AXRaise` cada vez que se activa otra app o una ventana pasa al frente, con una comprobación de seguridad cada segundo, y se pausa mientras hay un botón del ratón pulsado. El marco es un `NSPanel` que deja pasar los clics, justo encima de la ventana. **Live preview** transmite esa única ventana con ScreenCaptureKit (`SCStream`, 30 fps) a un panel flotante sin bordes que aparece en todos los Spaces, incluidos los de pantalla completa. Las ventanas fijadas se identifican por `CGWindowID`, así que las cerradas se quitan automáticamente.

**Cómo funciona PowerRename**

`RenameEngine`, lógica pura con pruebas unitarias, calcula cada nombre nuevo (buscar y reemplazar o `NSRegularExpression`, contador `{n}`, mayúsculas, separación de nombre y extensión) y comprueba choques por carpeta. Aplicar tiene dos fases: cada elemento pasa primero a un nombre temporal oculto y luego al definitivo, empezando por las rutas más profundas para que renombrar una carpeta no rompa las rutas de dentro; si algo falla, el elemento vuelve a su nombre. La selección del Finder llega con un pequeño Apple Event (permiso de Automatización) y el servicio se declara en `Info.plist` (`NSServices`).

**Cómo funciona Workspaces**

Al guardar, Tessellarium lee con la API de Accesibilidad la ventana estándar delantera de cada app abierta y convierte su marco en una ubicación: las zonas de la distribución actual de Zones que ocupa, o una posición relativa al área visible de la pantalla. `WorkspacePlanner`, lógica pura con pruebas unitarias, hace esta correspondencia y elige el monitor (ID guardado; si no, el mismo índice de izquierda a derecha; si no, el primero). `WorkspaceRunner` abre las apps que faltan con `NSWorkspace`, las muestra, espera hasta 10 segundos a una ventana, la saca del Dock y fija su marco con `AXUIElement`, igual que Zones encaja una ventana. Los espacios se guardan en el mismo JSON de ajustes que todo lo demás.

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
| Pruebas | 115 pruebas unitarias y de rendimiento |

### Privacidad y seguridad

- Sin analíticas ni telemetría. La única conexión es una consulta diaria, anónima y opcional a GitHub Releases (se desactiva en Ajustes).
- Ajustes en `~/Library/Application Support/Tessellarium/settings.json`.
- La Accesibilidad solo se usa para leer y cambiar la posición y el tamaño de las ventanas.
- Keyboard Manager necesita **Monitorización de entrada** para ver las pulsaciones. Las cambia al vuelo y nunca guarda, registra ni envía lo que escribes.
- Mouse Utilities no necesita permisos adicionales. Sus efectos dejan pasar los clics, solo se ven en tu pantalla y no graban nada.
- Always On Top: la vista previa en vivo usa Grabación de pantalla solo para mostrar en tu pantalla la ventana que elegiste. No se guarda ni se envía nada. El modo **On top** solo necesita Accesibilidad.
- PowerRename solo renombra los archivos que añades y muestra antes cada nombre nuevo. Para leer la selección del Finder pide una vez el permiso de **Automatización** para el Finder (*Ajustes del Sistema → Privacidad y seguridad → Automatización*).
- Workspaces usa el mismo permiso de Accesibilidad que Zones. Un espacio de trabajo solo guarda IDs y nombres de apps, IDs de monitores y posiciones de ventanas, en tu archivo de ajustes local.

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

**¿Cómo encuentro el puntero del ratón en un monitor grande o ultrapanorámico?**  
Pulsa Ctrl dos veces. Mouse Utilities oscurece la pantalla y muestra un círculo brillante alrededor del puntero. También puedes agitar el ratón o pulsar Ctrl + Option + Shift + F (teclado de PC: Ctrl + Alt + Mayús + F).

**¿Cómo resalto los clics del ratón en una grabación de pantalla o presentación en Mac?**  
Activa el resaltado de clics con Ctrl + Option + Shift + H o desde el menú. Cada clic muestra un anillo de color: amarillo para el izquierdo, rosa para el derecho.

**¿Puede la app mostrar los atajos con nombres de teclas de Windows?**  
Sí. En *Settings → General → Show keys as* elige nombres de Windows (Ctrl, Alt, Win), nombres de Mac (Ctrl, Option, Cmd) o símbolos de Mac (⌃ ⌥ ⌘).

**¿Cómo mantengo una ventana siempre encima en un Mac?**  
Haz clic en la ventana y pulsa Ctrl + Option + T (teclado de PC: Ctrl + Alt + T). Always On Top la vuelve a subir sobre las demás cuando algo la tapa y la marca con un marco de color. El mismo atajo la suelta.

**¿Puedo tener imagen en imagen de cualquier ventana en macOS?**  
Sí. Pulsa Ctrl + Option + Shift + T sobre una ventana y una vista previa en vivo flotará sobre todo, incluso sobre apps a pantalla completa. Es solo para ver; con doble clic vas a la original. Necesita el permiso de Grabación de pantalla.

**¿Cómo renombro varios archivos a la vez en un Mac?**  
Selecciona los archivos en el Finder y pulsa Ctrl + Option + R (teclado de PC: Ctrl + Alt + R). PowerRename se abre con esos archivos; escribe qué buscar y por qué reemplazarlo, revisa la vista previa y pulsa **Rename**. **Undo** devuelve los nombres anteriores.

**¿Existe PowerRename para macOS con expresiones regulares y numeración?**  
Sí. El PowerRename de Tessellarium admite expresiones regulares con grupos ($1, $2), numeración `{n}` con inicio, paso y cifras, cambios de mayúsculas y renombrar solo el nombre o solo la extensión, con una vista previa en vivo que omite los choques.

**¿Cómo abro un conjunto de apps con un atajo en un Mac?**  
Coloca las ventanas y pulsa **Save current windows as a workspace** en el menú de Tessellarium. Pulsa Ctrl + Option + Shift + 1 (teclado de PC: Ctrl + Alt + Shift + 1) para abrir el primer espacio: las apps que falten se inician y cada ventana vuelve a su zona.

**¿Existe PowerToys Workspaces para macOS?**  
Sí. El módulo Workspaces de Tessellarium guarda las apps junto con su monitor y su zona y las restaura con un atajo (hasta nueve espacios). Funciona con las distribuciones de Zones y se adapta si falta un monitor.

---

## Licencia

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium es un proyecto independiente. Se inspira en gestores de ventanas por zonas como Microsoft PowerToys FancyZones, pero no está afiliado, respaldado ni patrocinado por Microsoft. PowerToys y FancyZones son marcas comerciales de Microsoft Corporation. macOS es una marca comercial de Apple Inc.*
