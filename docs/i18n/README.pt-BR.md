<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: ferramentas gratuitas no estilo PowerToys para macOS. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**Ferramentas gratuitas no estilo PowerToys para macOS: zonas de janelas para monitores grandes e ultrawide, atalhos do Windows no Mac, ajudantes para o mouse, janelas sempre no topo, renomeação de arquivos em lote e espaços de trabalho de apps.**

Gratuito e de código aberto · Swift nativo · app da barra de menus · sem rastreamento

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · **Português** · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Para todos](#para-todos) · [Para desenvolvedores](#para-desenvolvedores) · [FAQ](#faq)

**Novo na 1.5.0:** 🗂️ Workspaces: salve os apps com que você trabalha e onde ficam as janelas, depois abra o conjunto inteiro nas zonas com Ctrl + Option + Shift + 1…9. Com ele, as seis ferramentas planejadas estão prontas. [Notas da versão](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [Registro de alterações](../../CHANGELOG.md)

</div>

---

## Para todos

### O que é o Tessellarium?

Tessellarium é um app gratuito e de código aberto para a barra de menus que traz **ferramentas no estilo PowerToys para o Mac**. Em vez de um app separado para cada pequena necessidade, você tem um só app com várias ferramentas (módulos) e ativa apenas as que precisa: organizar janelas em zonas, usar atalhos do Windows, achar o ponteiro, manter uma janela no topo, renomear muitos arquivos de uma vez e abrir com um atalho todo um conjunto de apps, cada um no seu lugar.

<img src="../../docs/assets/suite.svg" alt="Módulos do Tessellarium: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename e Workspaces" width="100%">

| | Módulo | O que faz | Experimente |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | Divide qualquer monitor, principalmente um ultrawide, em zonas suas e encaixa as janelas nelas. | Arraste uma janela segurando **Shift** |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | Remapeia teclas e atalhos. O modelo **Windows → Mac** faz Ctrl+C, Ctrl+V, Alt+Tab e Home/End funcionarem como no PC. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | Acha o ponteiro em telas grandes, destaca cliques, mostra uma mira. | Aperte **Ctrl** duas vezes |
| 📌 | **[Always On Top](#always-on-top)** | Mantém uma janela acima das outras ou faz uma prévia ao vivo flutuar, tipo picture-in-picture. | Clique numa janela e aperte **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | Renomeia muitos arquivos de uma vez: localizar e substituir, expressões regulares, numeração, maiúsculas, com prévia e Desfazer. | Selecione arquivos no Finder e aperte **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | Salva um conjunto de apps e onde ficam as janelas, depois abre todos nas zonas com um atalho. | Menu → **Save current windows as a workspace**, depois **Ctrl + Option + Shift + 1** |

### Um app, muitas ferramentas

- 🧰 **Escolha suas ferramentas.** Cada módulo liga e desliga nos ajustes, e todos ficam sob um único ícone na barra de menus.
- 🔒 **Privado.** Não coleta nada, não precisa de conta e guarda os ajustes em um único arquivo local.
- 🌍 **Interface em inglês e polonês**, conforme o idioma do macOS (pode ser alterado nos Ajustes).
- 🔔 **Avisos de atualização.** Uma vez por dia o app verifica os releases no GitHub; quando sai uma nova versão, você recebe uma notificação do macOS e um aviso no menu. Nada é instalado sozinho, e dá para desativar nos Ajustes.

### Instalação

> Requisitos: macOS 14 Sonoma ou mais recente (Apple silicon ou Intel).

Baixe o `Tessellarium-x.y.z.zip` mais recente em [Releases](https://github.com/stelmach-systems/tessellarium/releases), descompacte e arraste **Tessellarium.app** para Aplicativos. O app é assinado, mas não notarizado pela Apple: na primeira vez clique com o botão direito e escolha **Abrir** (ou Ajustes do Sistema → Privacidade e Segurança → **Abrir Mesmo Assim**). Prefere compilar? Leva dois minutos:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

Na primeira execução, permita o acesso de **Acessibilidade**: *Ajustes do Sistema → Privacidade e Segurança → Acessibilidade → Tessellarium*. O macOS exige isso de qualquer app que mova janelas de outros apps.

### Zones

O macOS consegue colocar uma janela na metade esquerda ou direita da tela. Em um monitor grande ou ultrawide isso não basta: você quer três, quatro ou cinco áreas, uma larga no meio e outras estreitas nas laterais. Com o Tessellarium você desenha essas áreas (**zonas**) uma vez e depois solta janelas nelas na hora.

<img src="../../docs/assets/how-it-works.svg" alt="Segure Shift ao arrastar uma janela: zonas de vidro aparecem e a janela se encaixa na zona destacada" width="100%">

- 🪟 **Encaixar arrastando.** Segure **⇧ Shift** enquanto arrasta uma janela pela barra de título. As zonas aparecem; solte sobre uma e a janela a preenche.
- 🧩 **Ocupar várias zonas.** Segure também **⌘ Command** e passe por várias zonas, ou solte a janela no espaço entre duas zonas.
- ⌨️ **Pelo teclado.** Mova, estique e maximize janelas sem tocar no mouse.
- 🎨 **Layouts seus.** Colunas, linhas, grades, uma área de foco larga ou uma tela totalmente livre. Mova e redimensione zonas; as bordas se atraem entre si.
- 🖥️ **Um layout por monitor.** O ultrawide recebe três colunas, a tela do notebook duas metades. Troque com um clique na barra de menus.

<img src="../../docs/assets/layouts.svg" alt="Modelos incluídos: foco central, três colunas, centro com laterais divididas, quatro colunas, grade" width="100%">

### Keyboard Manager

O Keyboard Manager muda o que as teclas e os atalhos fazem, em todos os apps ou só nos que você escolher. Ele foi feito para quem alterna entre Windows e Mac todos os dias, ou usa um teclado de PC com o Mac.

**Comece em três passos**

1. Abra *Settings → Keyboard Manager* e clique em **Add** ao lado de um modelo, por exemplo **Windows → Mac**.
2. Permita o **Monitoramento de Entrada**: *Ajustes do Sistema → Privacidade e Segurança → Monitoramento de Entrada → Tessellarium*. O módulo tenta de novo sozinho assim que o acesso for liberado.
3. Pronto. Ctrl+C copia, Home vai para o início da linha, Alt+Tab troca de app.

| Modelo | O que faz |
|---|---|
| **Windows → Mac** | **Ctrl + qualquer letra, número ou sinal de pontuação** funciona como ⌘ Cmd, com ou sem Shift: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R recarregar, Ctrl+L barra de endereço, Ctrl+T/W abas, Ctrl+Shift+T reabrir aba, Ctrl+Shift+N janela privada e assim por diante. Duas exceções: Ctrl+H e Ctrl+Q, porque ⌘H oculta e ⌘Q encerra um app. Ctrl+Y refaz. Atalhos com Ctrl + Option (como os do Zones) ficam intactos. Home/End e Ctrl+Home/End como no PC, Ctrl+←/→ pula por palavra, Ctrl+Backspace apaga uma palavra, Alt+Tab troca de app, Alt+F4 fecha a janela, a tecla Win sozinha abre o Spotlight, Print Screen e Win+Shift+S tiram capturas de tela. Terminais e máquinas virtuais mantêm o layout do Mac. Grupos adicionados antes recebem a nova regra do Ctrl automaticamente. |
| **Swap ⌃ and ⌘** | Control e Command trocam de lugar em todo lugar, inclusive nos cliques. O jeito mais simples de fazer o Ctrl funcionar como no PC. |
| **PC keyboard on a Mac** | Alt e Win da esquerda trocam de lugar, então ⌘ fica ao lado da barra de espaço como num teclado de Mac. O Alt direito (AltGr) continua igual, então acentos e ç saem como antes. |
| **Developer: text navigation** | Só a navegação no texto no estilo PC: Home/End, Ctrl+Home/End, Ctrl+setas e Ctrl+Backspace. Os atalhos com ⌘ continuam como no Mac. |

- **Seus próprios remapeamentos.** Clique em **Custom remap**, grave a tecla ou o atalho que você pressiona e depois o que deve ser enviado, ou desative a tecla. Um modificador também pode fazer algo quando pressionado sozinho (⌘ sozinho abre o Spotlight), e os modificadores podem ser trocados só de um lado do teclado.
- **Exceções por app.** Cada grupo de regras tem as listas *Off in* e *Only in*. Grupos mais acima na lista têm prioridade.
- **Bom saber.** Em campos de senha o macOS ativa a entrada segura e esconde o teclado de todos os apps, então os remapeamentos pausam ali. Caps Lock, fn/🌐 e Touch ID não podem ser remapeados. As regras valem para as teclas que você pressiona fisicamente.

### Mouse Utilities

Três pequenos ajudantes para monitores grandes ou vários monitores, apresentações e gravações de tela. Ligue e ajuste em *Settings → Mouse Utilities*; o destaque de cliques e a mira também têm chaves no menu da barra de menus.

| Ferramenta | O que faz | Como ativar |
|---|---|---|
| 🔦 **Find my mouse** | Escurece a tela e deixa um círculo claro em volta do ponteiro. Some com um clique, uma tecla ou depois de 3 segundos sem movimento. Tamanho do círculo e escurecimento ajustáveis. | Aperte **Ctrl** duas vezes, sacuda o mouse ou aperte **Ctrl + Option + Shift + F** (teclado de PC: Ctrl + Alt + Shift + F). A escolha fica nos ajustes. |
| 🟡 **Click highlighter** | Um anel colorido a cada clique: amarelo para o botão esquerdo, rosa para o direito. Cores e tamanho ajustáveis. | **Ctrl + Option + Shift + H** (teclado de PC: Ctrl + Alt + Shift + H) liga e desliga. |
| ➕ **Crosshairs** | Linhas atravessando todas as telas que se cruzam no ponteiro. Cor, espessura, opacidade e espaço em volta do ponteiro ajustáveis. | **Ctrl + Option + Shift + P** (teclado de PC: Ctrl + Alt + Shift + P) liga e desliga. |

O Find my mouse já funciona de início (Ctrl duas vezes); o destaque e a mira começam desligados. Os efeitos deixam os cliques passar, só existem enquanto aparecem e não precisam de permissão além de Acessibilidade.

### Always On Top

Mantenha uma janela à vista enquanto trabalha em outras: uma chamada de vídeo, um chat, notas, um log de build ou um vídeo. O macOS não dá aos apps um jeito público de fixar a janela de outro app, por isso o Tessellarium tem dois modos.

| Modo | O que faz | Atalho |
|---|---|---|
| 📌 **On top** | A janela real continua totalmente utilizável. Sempre que outra janela vem para a frente, o Tessellarium traz a fixada de volta para o topo (ela pode ficar coberta por uma fração de segundo). Uma moldura colorida a destaca. | Clique na janela e aperte **Ctrl + Option + T** (teclado de PC: Ctrl + Alt + T). O mesmo atalho solta. |
| 🖼️ **Live preview** | Uma cópia ao vivo e flutuante da janela, só para ver (picture-in-picture), acima de tudo, até de apps em tela cheia. Aparece no canto superior direito; arraste para mover, redimensione com proporção fixa, botão de fechar ao passar o mouse, clique duplo para ir ao original. | Clique na janela e aperte **Ctrl + Option + Shift + T** (teclado de PC: Ctrl + Alt + Shift + T). |

- Você pode fixar várias janelas. Elas aparecem no menu da barra de menus com um botão para soltar, e janelas fechadas saem da lista sozinhas. O outro atalho numa janela fixada troca o modo dela.
- Enquanto você segura um botão do mouse nada é trazido para o topo, então arrastar e selecionar nunca são interrompidos.
- *Settings → Always On Top*: moldura ligada ou não, sua cor (violeta por padrão) e espessura, opacidade da prévia, atalhos ligados ou não.
- **Live preview** precisa da permissão de **Gravação de Tela**, pedida no primeiro uso: *Ajustes do Sistema → Privacidade e Segurança → Gravação de Tela e Áudio do Sistema → Tessellarium*. **On top** precisa só de Acessibilidade.

### PowerRename

Renomeie dezenas ou centenas de arquivos de uma vez, como fotos de viagem, notas fiscais ou exportações, e veja cada nome novo antes de qualquer mudança.

**Três jeitos de começar**

1. Selecione arquivos no Finder e aperte **Ctrl + Option + R** (teclado de PC: Ctrl + Alt + R). Na primeira vez, o macOS pergunta se o Tessellarium pode controlar o Finder (ele só lê quais arquivos estão selecionados).
2. No Finder, clique com o botão direito → **Serviços** (ou **Ações Rápidas**) → **Rename with Tessellarium**.
3. No menu do Tessellarium → **Rename files…**, depois arraste arquivos para a janela ou clique em **Add files…**.

| Opção | O que faz |
|---|---|
| **Search for / Replace with** | Texto simples por padrão. Ligue **Regular expressions** para usar padrões e grupos (`$1`, `$2`). **Match case** e **All occurrences** são chaves. |
| **{n}** | Coloque `{n}` em *Replace with* (ex.: `Foto {n}`) para numerar os arquivos. Escolha início, passo e dígitos (001, 002…). |
| **Apply to** | Name only, Extension only ou Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case ou Sentence case. |
| **Files / Folders** | Escolha se renomeia arquivos, pastas ou ambos. |

- **Prévia ao vivo.** Cada linha mostra o nome atual e o novo. Nomes que colidiriam ou que o macOS não aceita são marcados e pulados, então nada é sobrescrito.
- **Renomeação segura e Desfazer.** Cada arquivo recebe primeiro um nome temporário e depois o final, então trocas (a → b, b → a) e mudanças só de maiúsculas (foto.JPG → foto.jpg) funcionam. **Undo** restaura a última renomeação.

### Workspaces

Salve os apps de um tipo de trabalho, por exemplo editor, navegador e chat, junto com o monitor e a zona de cada janela. Depois, um atalho abre os apps que faltam e coloca cada janela de volta no lugar.

**Como usar**

1. Organize as janelas do jeito que você gosta, de preferência em zonas.
2. No menu do Tessellarium, clique em **Save current windows as a workspace** (ou **Save current windows** em *Settings → Workspaces*). Para cada app visível o Tessellarium guarda a janela da frente: o monitor, a zona ou zonas que ela ocupa (ou a posição, se não estiver em uma zona) e o layout de zonas de cada monitor.
3. Depois aperte **Ctrl + Option + Shift + 1…9** (teclado de PC: Ctrl + Alt + Shift + 1…9) ou escolha o espaço no menu. Apps fechados abrem, janelas ocultas e minimizadas voltam e cada janela vai para sua zona.

- **Edite em *Settings → Workspaces*:** renomeie, mova para cima ou para baixo (a posição na lista é o número 1…9), **Add app…**, escolha onde cada app fica (uma zona, **Custom position** ou **Where the app opens it**), **Replace with current windows** ou exclua.
- **Opções de cada espaço:** **Set zone layouts** também muda cada monitor para o layout salvo; **Hide other apps** oculta todos os apps que não fazem parte do espaço.
- **Outros monitores?** Se um monitor salvo não estiver conectado, as janelas dele vão para o monitor na mesma posição da esquerda para a direita. Os atalhos podem ser desligados em *Settings → Workspaces*.

### Atualizações

Uma vez por dia o Tessellarium pergunta ao GitHub Releases, de forma anônima, se existe uma versão mais nova. Quando existe, aparece um ponto no ícone da barra de menus, o menu mostra o que mudou com **Download** e **Skip this version**, e você recebe uma notificação do macOS por versão. Nada é baixado nem instalado sozinho: **Download** abre a página da versão e você substitui o app em Aplicativos. Seus ajustes e layouts continuam. Desative a verificação diária ou a notificação, ou clique em **Check now**, em *Settings → General → Updates*.

### Atalhos de teclado

Os símbolos são nomes de teclas do Mac. Veja o que significam e qual é a tecla num teclado de Windows (PC):

| Símbolo | Tecla do Mac | Teclado de PC |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

Com o modelo *PC keyboard on a Mac*, Alt e Win da esquerda trocam de lugar, então ⌘ passa a ser a tecla ao lado da barra de espaço.

No app você escolhe como os atalhos são escritos: *Settings → General → Show keys as* → **nomes do Mac** (Ctrl + Option + Shift + H, padrão), **nomes do Windows** (Ctrl + Alt + Shift + H) ou **símbolos do Mac** (⌃⌥⇧H).

| Atalho | Ação |
|---|---|
| ⇧ Shift + arrastar | Mostrar zonas e encaixar a janela |
| ⇧ ⌘ + arrastar<br><sub>Shift + Command + arrastar · PC: Shift + Win + arrastar</sub> | Ocupar várias zonas |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | Mover a janela para a zona anterior / seguinte (depois para o próximo monitor) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | Esticar a janela sobre a zona vizinha |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | Colocar a janela na zona 1–9 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | Preencher a tela inteira |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | Abrir o editor de layouts |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | Achar o mouse (Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | Ligar / desligar o destaque de cliques |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | Ligar / desligar a mira |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | Fixar / soltar no topo a janela clicada (Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | Prévia ao vivo da janela acima de tudo |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Renomear os arquivos selecionados no Finder (PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | Abrir o espaço de trabalho 1…9 (Workspaces) |

As teclas de arraste podem ser alteradas em *Ajustes → Zones*.

---

## Para desenvolvedores

### Arquitetura

<img src="../../docs/assets/modules.svg" alt="Arquitetura: app da barra de menus, registro de módulos com serviços compartilhados, módulos Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename e Workspaces e módulos futuros" width="100%">

O Tessellarium é um app nativo da barra de menus em **Swift 5.9, SwiftUI e AppKit**, criado como Swift Package. Foi pensado como uma suíte: cada ferramenta é um **módulo** que se conecta a um núcleo comum (ajustes, permissões, atalhos, kit de interface).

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

**Como o Keyboard Manager funciona**

Um `CGEventTap` ativo no nível HID roda na própria thread, então uma thread principal ocupada nunca deixa a digitação lenta. Cada evento de tecla passa pelo `RemapCore`, uma máquina de estados pura com testes unitários: as regras correspondem às teclas pressionadas fisicamente, uma tecla remapeada é recriada com `CGEvent(keyboardEventSource:)` para que seus caracteres correspondam à nova tecla, e as trocas de modificadores reescrevem só os eventos que nenhuma regra pegou. As regras são compiladas para o app em primeiro plano, então as exceções por app não custam nada durante a digitação. Em campos de senha o macOS ativa a entrada segura e esconde as teclas de qualquer tap, por isso o remapeamento pausa ali.

**Como o Mouse Utilities funciona**

Monitores `NSEvent` observam o mouse e as teclas modificadoras só enquanto uma ferramenta precisa deles. O `MouseLogic`, lógica pura com testes unitários, detecta o Ctrl duplo e a sacudida do mouse e calcula as linhas da mira. Cada efeito é um `NSPanel` sem borda que deixa os cliques passar (`ignoresMouseEvents`), um por tela, e só existe enquanto está visível, então nada é desenhado em repouso.

**Como o Always On Top funciona**

O macOS não oferece aos apps uma API pública para mudar o nível das janelas de outros apps. Por isso o **On top** traz a janela real de volta com `AXRaise` sempre que outro app é ativado ou uma janela vem para a frente, com uma verificação de segurança a cada segundo, e pausa enquanto um botão do mouse está pressionado. A moldura é um `NSPanel` que deixa os cliques passar, logo acima da janela. O **Live preview** transmite essa única janela com ScreenCaptureKit (`SCStream`, 30 fps) para um painel flutuante sem borda que aparece em todos os Spaces, inclusive em tela cheia. As janelas fixadas são identificadas pelo `CGWindowID`, então as fechadas saem automaticamente.

**Como o PowerRename funciona**

O `RenameEngine`, lógica pura com testes unitários, calcula cada nome novo (localizar e substituir ou `NSRegularExpression`, contador `{n}`, maiúsculas, separação de nome e extensão) e verifica colisões por pasta. A aplicação tem duas fases: cada item vai primeiro para um nome temporário oculto e depois para o final, começando pelos caminhos mais profundos, para que renomear uma pasta não quebre os caminhos dentro dela; se algo falhar, o item volta ao nome antigo. A seleção do Finder chega por um pequeno Apple Event (permissão de Automação) e o serviço é declarado no `Info.plist` (`NSServices`).

**Como o Workspaces funciona**

Ao salvar, o Tessellarium lê pela API de Acessibilidade a janela padrão da frente de cada app aberto e transforma o quadro dela em uma posição: as zonas do layout atual do Zones que ela ocupa, ou uma posição relativa à área visível da tela. O `WorkspacePlanner`, lógica pura com testes unitários, faz essa correspondência e escolhe o monitor (ID salvo, senão o mesmo índice da esquerda para a direita, senão o primeiro). O `WorkspaceRunner` abre os apps que faltam com `NSWorkspace`, mostra-os, espera até 10 segundos por uma janela, tira-a do Dock e define o quadro com `AXUIElement`, como o Zones encaixa uma janela. Os espaços ficam no mesmo JSON de ajustes que o resto.

**Como o Zones funciona**

1. Um `CGEventTap` só de escuta observa arrastes com o botão esquerdo. No primeiro evento ele encontra a janela sob o cursor (`AXUIElementCopyElementAtPosition`) e confirma que ela está mesmo se movendo, e não sendo redimensionada nem selecionando texto.
2. Enquanto a tecla está pressionada, o cursor é testado contra os retângulos de zona em cache; um `NSPanel` que deixa passar os cliques desenha as zonas com desfoque `NSVisualEffectView`.
3. Ao soltar, a janela é redimensionada e movida com `AXUIElementSetAttributeValue` (tamanho → posição → tamanho, o que trata a passagem entre monitores).
4. As zonas são guardadas como frações (0…1) da área útil da tela, então um layout serve para qualquer resolução. Os layouts são atribuídos por UUID da tela.

**Adicionar um módulo**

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

### Compilar, testar, medir

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

O `build-app.sh` assina com uma identidade local estável quando ela existe, para que a permissão de Acessibilidade sobreviva às recompilações; caso contrário, assina ad hoc. Escolha uma com `SIGN_IDENTITY`. `--bench` executa 6 000 eventos de arraste e imprime JSON.

### Desempenho (Apple silicon, build release)

| Métrica | Resultado |
|---|---|
| CPU em repouso | 0 % (sem consultas depois da permissão) |
| Memória em repouso | ≈ 30 MB |
| Detecção de zona por evento de arraste | ≈ 0,2 µs (um quadro a 120 Hz dura 8 300 µs) |
| Tratamento completo de um evento | 0,003–0,03 ms |
| Redesenho da sobreposição ao mudar o destaque | ≈ 1 ms |
| Vazamentos no código do app (`leaks --atExit`) | 0 |
| Testes | 115 testes unitários e de desempenho |

### Privacidade e segurança

- Sem análises, sem telemetria. A única conexão é uma verificação diária, anônima e opcional dos releases no GitHub (dá para desativar nos Ajustes).
- Ajustes em `~/Library/Application Support/Tessellarium/settings.json`.
- A Acessibilidade é usada só para ler e definir posição e tamanho das janelas.
- O Keyboard Manager precisa do **Monitoramento de Entrada** para ver as teclas pressionadas. Ele as altera na passagem e nunca salva, registra nem envia o que você digita.
- O Mouse Utilities não precisa de permissão extra. Os efeitos deixam os cliques passar, aparecem só na sua tela e não gravam nada.
- Always On Top: a prévia ao vivo usa a Gravação de Tela só para mostrar na sua tela a janela que você escolheu. Nada é salvo nem enviado. O modo **On top** precisa só de Acessibilidade.
- O PowerRename só renomeia os arquivos que você adiciona e mostra antes cada nome novo. Para ler a seleção do Finder, pede uma vez a permissão de **Automação** para o Finder (*Ajustes do Sistema → Privacidade e Segurança → Automação*).
- O Workspaces usa a mesma permissão de Acessibilidade do Zones. Um espaço de trabalho guarda só IDs e nomes de apps, IDs de monitores e posições de janelas, no seu arquivo de ajustes local.

### Contribuir

Issues e pull requests são bem-vindos. Rode `swift test` antes de abrir um pull request.

---

## FAQ

**Como encaixo janelas em zonas personalizadas no Mac?**  
Instale o Tessellarium, permita a Acessibilidade e segure ⇧ Shift enquanto arrasta uma janela. Escolha ou crie um layout no editor (⌃⌥E = Control+Option+E).

**Existe uma alternativa ao FancyZones para macOS?**  
Sim. O Tessellarium leva a mesma ideia, layouts de zonas próprios com encaixe ao arrastar e zonas combinadas, ao Mac como app nativo, gratuito e de código aberto.

**Como divido um monitor ultrawide de 49 polegadas em três ou mais áreas?**  
Escolha o modelo *Foco central* ou *3 / 4 colunas*, ou desenhe seu próprio layout, e atribua-o ao monitor pela barra de menus.

**Qual a diferença para Rectangle, Magnet, Moom ou Loop?**  
São ótimas ferramentas, focadas principalmente em posições predefinidas, como metades e terços. O Tessellarium é focado nos seus próprios layouts de zonas por monitor, com editor visual e encaixe por arrastar e soltar, o que mais importa em telas grandes e ultrawide.

**Funciona com vários monitores?**  
Sim. Cada tela tem seu próprio layout, e ⌃⌥←/→ (Control+Option+←/→) leva a janela ao próximo monitor depois da última zona.

**Ele coleta dados?**  
Não. Ele só envia uma requisição diária e anônima ao GitHub para saber a versão mais recente, e você pode desativá-la.

**Como uso os atalhos de teclado do Windows no Mac?**  
Adicione o modelo *Windows → Mac* no Keyboard Manager. Ctrl+C/V/X/Z, Home/End, Ctrl+setas, Alt+Tab e Alt+F4 passam a funcionar como no Windows, e terminais e máquinas virtuais mantêm o layout do Mac.

**Existe uma alternativa mais simples e gratuita ao Karabiner-Elements?**  
Para remapeamentos do dia a dia, sim. O Keyboard Manager oferece modelos prontos, gravação dos seus próprios remapeamentos e exceções por app numa janela de ajustes comum, sem arquivos de configuração e sem driver de sistema. Para regras muito complexas, o Karabiner-Elements continua sendo a ferramenta certa.

**Posso usar um teclado de PC com o Mac?**  
Sim. O modelo *PC keyboard on a Mac* troca Alt e Win da esquerda para que ⌘ fique ao lado da barra de espaço, e o Alt direito (AltGr) continua digitando caracteres especiais.

**O Keyboard Manager grava o que eu digito?**  
Não. Ele altera os eventos de teclado na passagem e nunca os salva nem envia. O macOS pede o Monitoramento de Entrada porque todo app que remapeia teclas precisa ver as teclas pressionadas.

**Como atualizo o Tessellarium?**  
O app consulta o GitHub uma vez por dia e mostra um ponto no ícone da barra de menus quando sai uma versão nova. Clique em **Download** e substitua o app em Aplicativos. Ajustes e layouts continuam. Todas as mudanças estão no [changelog](../../CHANGELOG.md).

**Como acho o ponteiro do mouse num monitor grande ou ultrawide?**  
Aperte Ctrl duas vezes. O Mouse Utilities escurece a tela e mostra um círculo claro em volta do ponteiro. Você também pode sacudir o mouse ou apertar Ctrl + Option + Shift + F (teclado de PC: Ctrl + Alt + Shift + F).

**Como destaco os cliques do mouse numa gravação de tela ou apresentação no Mac?**  
Ligue o destaque de cliques com Ctrl + Option + Shift + H ou pelo menu. Cada clique mostra um anel colorido: amarelo para o esquerdo, rosa para o direito.

**O app pode mostrar os atalhos com nomes de teclas do Windows?**  
Sim. Em *Settings → General → Show keys as* escolha nomes do Windows (Ctrl, Alt, Win), nomes do Mac (Ctrl, Option, Cmd) ou símbolos do Mac (⌃ ⌥ ⌘).

**Como manter uma janela sempre no topo no Mac?**  
Clique na janela e aperte Ctrl + Option + T (teclado de PC: Ctrl + Alt + T). O Always On Top a traz de volta acima das outras quando algo a cobre e a marca com uma moldura colorida. O mesmo atalho solta.

**Dá para ter picture-in-picture de qualquer janela no macOS?**  
Sim. Aperte Ctrl + Option + Shift + T numa janela e uma prévia ao vivo flutua sobre tudo, até sobre apps em tela cheia. Ela é só para ver; um clique duplo leva ao original. Precisa da permissão de Gravação de Tela.

**Como renomear vários arquivos de uma vez no Mac?**  
Selecione os arquivos no Finder e aperte Ctrl + Option + R (teclado de PC: Ctrl + Alt + R). O PowerRename abre com esses arquivos; digite o que procurar e pelo que substituir, confira a prévia e clique em **Rename**. **Undo** devolve os nomes antigos.

**Existe PowerRename para macOS com expressões regulares e numeração?**  
Sim. O PowerRename do Tessellarium aceita expressões regulares com grupos ($1, $2), numeração `{n}` com início, passo e dígitos, mudança de maiúsculas e renomear só o nome ou só a extensão, com prévia ao vivo que pula colisões.

**Como abro um conjunto de apps com um atalho no Mac?**  
Organize as janelas e clique em **Save current windows as a workspace** no menu do Tessellarium. Aperte Ctrl + Option + Shift + 1 (teclado de PC: Ctrl + Alt + Shift + 1) para abrir o primeiro espaço: os apps que faltam abrem e cada janela volta para sua zona.

**Existe PowerToys Workspaces para macOS?**  
Sim. O módulo Workspaces do Tessellarium salva os apps junto com o monitor e a zona e os restaura com um atalho (até nove espaços). Ele funciona com os layouts do Zones e se adapta quando falta um monitor.

---

## Licença

[MIT](../../LICENSE) © 2026 stelmach-systems

*O Tessellarium é um projeto independente. Ele se inspira em gerenciadores de janelas por zonas, como o Microsoft PowerToys FancyZones, mas não é afiliado, endossado nem patrocinado pela Microsoft. PowerToys e FancyZones são marcas registradas da Microsoft Corporation. macOS é uma marca registrada da Apple Inc.*
