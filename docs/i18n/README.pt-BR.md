<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: zonas de janelas personalizadas para macOS" width="100%">

# Tessellarium

**Zonas de janelas personalizadas para macOS. Divida qualquer monitor, principalmente um ultrawide de 49", no seu próprio layout e encaixe janelas com um arraste ou um atalho.**

Gratuito e de código aberto · Swift nativo · app da barra de menus · sem rastreamento

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · **Português** · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[Para todos](#para-todos) · [Para desenvolvedores](#para-desenvolvedores) · [FAQ](#faq)

**Novo na 1.1.0:** ⌨️ Keyboard Manager, remapeamento de teclas e atalhos com o modelo **Windows → Mac** pronto. [Notas da versão](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [Registro de alterações](../../CHANGELOG.md)

</div>

---

## Para todos

### O que é o Tessellarium?

O macOS consegue colocar uma janela na metade esquerda ou direita da tela. Em um monitor grande ou ultrawide isso não basta: você quer três, quatro ou cinco áreas, uma larga no meio e outras estreitas nas laterais. Com o Tessellarium você desenha essas áreas (**zonas**) uma vez e depois solta janelas nelas na hora.

<img src="../../docs/assets/how-it-works.svg" alt="Segure Shift ao arrastar uma janela: zonas de vidro aparecem e a janela se encaixa na zona destacada" width="100%">

### O que você pode fazer

- 🪟 **Encaixar arrastando.** Segure **⇧ Shift** enquanto arrasta uma janela pela barra de título. As zonas aparecem; solte sobre uma e a janela a preenche.
- 🧩 **Ocupar várias zonas.** Segure também **⌘ Command** e passe por várias zonas, ou solte a janela no espaço entre duas zonas.
- ⌨️ **Pelo teclado.** Mova, estique e maximize janelas sem tocar no mouse.
- 🎨 **Layouts seus.** Colunas, linhas, grades, uma área de foco larga ou uma tela totalmente livre. Mova e redimensione zonas; as bordas se atraem entre si.
- 🖥️ **Um layout por monitor.** O ultrawide recebe três colunas, a tela do notebook duas metades. Troque com um clique na barra de menus.
- ⌨️ **Keyboard Manager.** Remapeie qualquer tecla ou atalho, em todo lugar ou só em apps escolhidos. Modelos prontos: **Windows → Mac** (Ctrl+C/V/X/Z, Home/End, Ctrl+setas, Alt+Tab, Alt+F4, tecla Win para o Spotlight), troca Ctrl ↔ ⌘, teclado de PC no Mac e navegação de texto para desenvolvedores. Terminais e máquinas virtuais mantêm o layout do Mac.
- 🔒 **Privado.** Não coleta nada, não precisa de conta e guarda os ajustes em um único arquivo local.
- 🌍 **Interface em inglês e polonês**, conforme o idioma do macOS (pode ser alterado nos Ajustes).
- 🔔 **Avisos de atualização.** Uma vez por dia o app verifica os releases no GitHub; quando sai uma nova versão, você recebe uma notificação do macOS e um aviso no menu. Nada é instalado sozinho, e dá para desativar nos Ajustes.

<img src="../../docs/assets/layouts.svg" alt="Modelos incluídos: foco central, três colunas, centro com laterais divididas, quatro colunas, grade" width="100%">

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

### Atalhos de teclado

| Atalho | Ação |
|---|---|
| ⇧ + arrastar | Mostrar zonas e encaixar a janela |
| ⇧ ⌘ + arrastar | Ocupar várias zonas |
| ⌃ ⌥ ← / → | Mover a janela para a zona anterior / seguinte (depois para o próximo monitor) |
| ⌃ ⌥ ⇧ ← / → | Esticar a janela sobre a zona vizinha |
| ⌃ ⌥ 1 … 9 | Colocar a janela na zona 1–9 |
| ⌃ ⌥ ↩ | Preencher a tela inteira |
| ⌃ ⌥ E | Abrir o editor de layouts |

As teclas de arraste podem ser alteradas em *Ajustes → Zones*.

---

## Para desenvolvedores

### Arquitetura

<img src="../../docs/assets/modules.svg" alt="Arquitetura: app da barra de menus, registro de módulos com serviços compartilhados, módulo Zones e módulos futuros" width="100%">

O Tessellarium é um app nativo da barra de menus em **Swift 5.9, SwiftUI e AppKit**, criado como Swift Package. Foi pensado como uma suíte: cada ferramenta é um **módulo** que se conecta a um núcleo comum (ajustes, permissões, atalhos, kit de interface).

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
| Testes | 71 testes unitários e de desempenho |

### Privacidade e segurança

- Sem análises, sem telemetria. A única conexão é uma verificação diária, anônima e opcional dos releases no GitHub (dá para desativar nos Ajustes).
- Ajustes em `~/Library/Application Support/Tessellarium/settings.json`.
- A Acessibilidade é usada só para ler e definir posição e tamanho das janelas.

### Contribuir

Issues e pull requests são bem-vindos. Rode `swift test` antes de abrir um pull request.

---

## FAQ

**Como encaixo janelas em zonas personalizadas no Mac?**  
Instale o Tessellarium, permita a Acessibilidade e segure ⇧ Shift enquanto arrasta uma janela. Escolha ou crie um layout no editor (⌃⌥E).

**Existe uma alternativa ao FancyZones para macOS?**  
Sim. O Tessellarium leva a mesma ideia, layouts de zonas próprios com encaixe ao arrastar e zonas combinadas, ao Mac como app nativo, gratuito e de código aberto.

**Como divido um monitor ultrawide de 49 polegadas em três ou mais áreas?**  
Escolha o modelo *Foco central* ou *3 / 4 colunas*, ou desenhe seu próprio layout, e atribua-o ao monitor pela barra de menus.

**Qual a diferença para Rectangle, Magnet, Moom ou Loop?**  
São ótimas ferramentas, focadas principalmente em posições predefinidas, como metades e terços. O Tessellarium é focado nos seus próprios layouts de zonas por monitor, com editor visual e encaixe por arrastar e soltar, o que mais importa em telas grandes e ultrawide.

**Funciona com vários monitores?**  
Sim. Cada tela tem seu próprio layout, e ⌃⌥←/→ leva a janela ao próximo monitor depois da última zona.

**Ele coleta dados?**  
Não. Ele só envia uma requisição diária e anônima ao GitHub para saber a versão mais recente, e você pode desativá-la.

---

## Licença

[MIT](../../LICENSE) © 2026 stelmach-systems

*O Tessellarium é um projeto independente. Ele se inspira em gerenciadores de janelas por zonas, como o Microsoft PowerToys FancyZones, mas não é afiliado, endossado nem patrocinado pela Microsoft. PowerToys e FancyZones são marcas registradas da Microsoft Corporation. macOS é uma marca registrada da Apple Inc.*
