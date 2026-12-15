<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium:macOS 自定义窗口区域" width="100%">

# Tessellarium

**PowerToys 风格的免费 macOS 工具。Zones 可把任何显示器(尤其是 49 英寸带鱼屏)划分成你自己的布局,一次拖动或一个快捷键就能把窗口放进去。Keyboard Manager 可重新映射按键,把 Windows 快捷键带到 Mac 上。**

免费开源 · 原生 Swift · 菜单栏应用 · 无追踪

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · **简体中文** · [한국어](README.ko.md)

[面向所有人](#面向所有人) · [面向开发者](#面向开发者) · [FAQ](#faq)

**1.1.0 新功能：** ⌨️ Keyboard Manager，重新映射按键和快捷键，自带 **Windows → Mac** 模板。[发布说明](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [更新日志](../../CHANGELOG.md)

</div>

---

## 面向所有人

### Tessellarium 是什么?

macOS 可以把窗口放到屏幕的左半边或右半边。但在大显示器或带鱼屏上这远远不够:你需要三个、四个甚至五个区域,中间一个宽的,两侧几个窄的。Tessellarium 让你只需画一次这些区域(**区域/Zones**),之后就能瞬间把窗口放进去。

Tessellarium 是一套工具:每个工具都是可以开关的模块。**Zones** 负责排列窗口,**Keyboard Manager**(1.1 新增)改变按键和快捷键的作用,例如让 Ctrl+C 像在 Windows 上一样复制。更多模块正在路上。

<img src="../../docs/assets/how-it-works.svg" alt="拖动窗口时按住 Shift:出现玻璃质感的区域,窗口吸附到高亮区域" width="100%">

### 功能

- 🪟 **拖动吸附。** 按住 **⇧ Shift** 拖动窗口标题栏,区域随即出现;在某个区域上松开,窗口就会填满它。
- 🧩 **跨越多个区域。** 再按住 **⌘ Command** 划过多个区域,或者把窗口放到两个区域之间的空隙。
- ⌨️ **键盘操作。** 不碰鼠标即可移动、拉伸和最大化窗口。
- 🎨 **自定义布局。** 列、行、网格、宽大的专注区,或完全自由的画布。可以移动和调整区域大小,边缘会相互吸附。
- 🖥️ **每台显示器一个布局。** 带鱼屏用三列,笔记本屏幕用左右两半。在菜单栏一键切换。
- ⌨️ **Keyboard Manager。** 重新映射任意按键或快捷键,可全局生效,也可只在指定应用中生效。现成模板:**Windows → Mac**(Ctrl+C/V/X/Z、Home/End、Ctrl+方向键、Alt+Tab、Alt+F4、Win 键打开 Spotlight)、Ctrl ↔ ⌘ 互换、在 Mac 上使用 PC 键盘,以及面向开发者的文本导航。终端和虚拟机保持 Mac 键位。
- 🔒 **注重隐私。** 不收集任何数据,无需账户,设置保存在一个本地文件中。
- 🌍 **英文和波兰文界面**,跟随 macOS 语言(可在设置中更改)。
- 🔔 **更新提醒**。应用每天检查一次 GitHub Releases,有新版本时会发送 macOS 通知并在菜单中显示横幅。不会自动安装任何内容,可在设置中关闭。

<img src="../../docs/assets/layouts.svg" alt="内置模板:居中专注、三列、中间加分割两侧、四列、网格" width="100%">

### Keyboard Manager

Keyboard Manager 可以在所有应用或仅在你选择的应用中改变按键和快捷键的作用。它适合每天在 Windows 和 Mac 之间切换的人,或在 Mac 上使用 PC 键盘的人。

**三步上手**

1. 打开 *Settings → Keyboard Manager*,在某个模板(例如 **Windows → Mac**)旁点击 **Add**。
2. 允许 **输入监控**:*系统设置 → 隐私与安全性 → 输入监控 → Tessellarium*。授权后模块会自动重试。
3. 完成。Ctrl+C 复制,Home 跳到行首,Alt+Tab 切换应用。

| 模板 | 作用 |
|---|---|
| **Windows → Mac** | Ctrl+C / V / X / Z / Y / A / S / F / N / O / P / T / W 相当于 ⌘;Home/End 和 Ctrl+Home/End 与 PC 一致;Ctrl+←/→ 按单词跳转;Ctrl+Backspace 删除一个单词;Alt+Tab 切换应用;Alt+F4 关闭窗口;单按 Win 键打开 Spotlight;Print Screen 和 Win+Shift+S 截图。终端和虚拟机保持 Mac 键位。 |
| **Swap ⌃ and ⌘** | Control 与 Command 在所有地方互换,包括点击。让 Ctrl 像在 PC 上一样工作的最简单方法。 |
| **PC keyboard on a Mac** | 互换左侧 Alt 与 Win,让 ⌘ 像 Mac 键盘一样位于空格键旁。右 Alt(AltGr)保持不变,特殊字符照常输入。 |
| **Developer: text navigation** | 只改 PC 风格的文本移动:Home/End、Ctrl+Home/End、Ctrl+方向键和 Ctrl+Backspace。⌘ 快捷键保持 Mac 习惯。 |

- **自定义映射。** 点击 **Custom remap**,录制你按下的按键或快捷键,再录制要发送的那个,或直接禁用该键。修饰键单独轻按时也可以触发操作(单按 ⌘ 打开 Spotlight),还可以只交换键盘一侧的修饰键。
- **按应用例外。** 每个规则组都有 *Off in* 和 *Only in* 应用列表。列表中靠上的组优先。
- **注意事项。** 在密码框中 macOS 会开启安全输入并对所有应用隐藏键盘,因此映射会暂停。Caps Lock、fn/🌐 和 Touch ID 无法重新映射。规则匹配的是你实际按下的物理按键。

### 更新

Tessellarium 每天匿名向 GitHub Releases 查询一次是否有新版本。有新版本时,菜单栏图标上会出现一个圆点,菜单中显示更新内容以及 **Download** 和 **Skip this version** 按钮,每个版本会收到一次 macOS 通知。不会自动下载或安装:**Download** 会打开发布页面,由你替换“应用程序”文件夹中的应用。设置和布局都会保留。可在 *Settings → General → Updates* 中关闭每日检查或通知,或点击 **Check now** 手动检查。

### 安装

> 系统要求:macOS 14 Sonoma 或更高版本(Apple 芯片或 Intel)。

从 [Releases](https://github.com/stelmach-systems/tessellarium/releases) 下载最新的 `Tessellarium-x.y.z.zip`,解压后把 **Tessellarium.app** 拖到“应用程序”。应用已签名但未经 Apple 公证,首次打开请右键点按并选择 **打开**(或前往 系统设置 → 隐私与安全性 → **仍要打开**)。想自己构建?只需两分钟:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

首次启动时请允许**辅助功能**权限:*系统设置 → 隐私与安全性 → 辅助功能 → Tessellarium*。macOS 要求所有移动其他应用窗口的应用获得此权限。

### 键盘快捷键

这些符号是 Mac 的按键名称。它们的含义以及在 Windows(PC)键盘上对应的按键如下:

| 符号 | Mac 按键 | PC 键盘 |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

使用 *PC keyboard on a Mac* 模板时,左侧 Alt 与 Win 互换,空格键旁的键就成了 ⌘。

| 快捷键 | 作用 |
|---|---|
| ⇧ Shift + 拖动 | 显示区域并吸附窗口 |
| ⇧ ⌘ + 拖动<br><sub>Shift + Command + 拖动 · PC: Shift + Win + 拖动</sub> | 跨越多个区域 |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | 移到上一个 / 下一个区域(最后一个区域之后移到下一台显示器) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | 把窗口拉伸到相邻区域 |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | 把窗口放进第 1–9 个区域 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | 铺满整个屏幕 |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | 打开布局编辑器 |

拖动用的按键可在 *设置 → Zones* 中修改。

---

## 面向开发者

### 架构

<img src="../../docs/assets/modules.svg" alt="架构:菜单栏应用、带共享服务的模块注册表、Zones 模块及未来的模块" width="100%">

Tessellarium 是用 **Swift 5.9、SwiftUI 和 AppKit** 编写的原生菜单栏应用,以 Swift Package 形式构建。它被设计为一套工具:每个工具都是一个接入公共核心(设置、权限、快捷键、UI 组件)的**模块**。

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

**Keyboard Manager 的工作原理**

HID 层的主动 `CGEventTap` 运行在独立线程上,所以主线程繁忙时也不会拖慢输入。每个按键事件都经过 `RemapCore`,这是一个带单元测试的纯状态机:规则匹配实际按下的物理按键;被映射的按键通过 `CGEvent(keyboardEventSource:)` 重新生成,使其字符与新按键一致;修饰键交换只改写没有被任何规则处理的事件。规则按前台应用编译,因此按应用例外在输入时没有任何开销。在密码框中 macOS 会开启安全输入并对所有 tap 隐藏按键,所以映射会在那里暂停。

**Zones 的工作原理**

1. 一个只监听的 `CGEventTap` 观察鼠标左键拖动。第一次拖动事件时,它通过 `AXUIElementCopyElementAtPosition` 找到光标下的窗口,并确认窗口确实在移动,而不是在调整大小或选择文本。
2. 按住修饰键时,光标位置会与缓存的区域矩形进行比对;一个可点击穿透的 `NSPanel` 用 `NSVisualEffectView` 模糊效果绘制区域。
3. 松开鼠标后,通过 `AXUIElementSetAttributeValue` 设置窗口大小和位置(大小 → 位置 → 大小,可正确处理跨显示器移动)。
4. 区域以屏幕可用面积的比例(0…1)保存,因此同一布局适用于任何分辨率。布局按显示器 UUID 分配。

**添加模块**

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

### 构建、测试、基准

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

如果存在稳定的本地签名身份,`build-app.sh` 会用它签名,这样重新构建后辅助功能权限仍然有效;否则使用临时(ad hoc)签名。可通过 `SIGN_IDENTITY` 指定。`--bench` 会运行 6 000 次拖动事件并输出 JSON。

### 性能(Apple 芯片,release 构建)

| 指标 | 结果 |
|---|---|
| 空闲时 CPU | 0 %(授权后不再轮询) |
| 空闲时内存 | 约 30 MB |
| 每次拖动事件的区域命中检测 | 约 0.2 µs(120 Hz 的一帧为 8 300 µs) |
| 单个事件的完整处理 | 0.003–0.03 ms |
| 高亮变化时的覆盖层重绘 | 约 1 ms |
| 应用代码内存泄漏(`leaks --atExit`) | 0 |
| 测试 | 71 个单元测试和性能测试 |

### 隐私与安全

- 无分析,无遥测。唯一的网络请求是每天一次的匿名 GitHub Releases 新版本检查(可在设置中关闭)。
- 设置文件:`~/Library/Application Support/Tessellarium/settings.json`。
- 辅助功能权限仅用于读取和设置窗口的位置与大小。
- Keyboard Manager 需要 **输入监控** 权限才能看到按键。它只在按键经过时改写,从不保存、记录或发送你输入的内容。

### 参与贡献

欢迎提交 Issue 和 Pull Request。提交 Pull Request 前请运行 `swift test`。

---

## FAQ

**如何在 Mac 上把窗口吸附到自定义区域?**  
安装 Tessellarium,允许辅助功能权限,然后按住 ⇧ Shift 拖动窗口。在布局编辑器(⌃⌥E = Control+Option+E)中选择或设计布局。

**macOS 上有 FancyZones 的替代品吗?**  
有。Tessellarium 把同样的理念,即支持拖动吸附和跨区域的自定义区域布局,以原生、免费、开源的 Mac 应用形式带到 Mac 上。

**如何把 49 英寸带鱼屏分成三个或更多区域?**  
选择 *居中专注* 或 *3 / 4 列* 模板,或自己绘制布局,然后在菜单栏把它分配给该显示器。

**它和 Rectangle、Magnet、Moom、Loop 有什么不同?**  
这些都是很好的工具,主要围绕半屏、三分之一屏等预设位置设计。Tessellarium 围绕你为每台显示器自定义的区域布局,并提供可视化编辑器和拖放吸附,这在大屏和带鱼屏上最为重要。

**支持多显示器吗?**  
支持。每台显示器有自己的布局,⌃⌥←/→ (Control+Option+←/→) 在最后一个区域之后会把窗口移到下一台显示器。

**会收集数据吗?**  
不会。它只会每天匿名向 GitHub 查询一次最新版本号,而且可以关闭。

**如何在 Mac 上使用 Windows 键盘快捷键?**  
在 Keyboard Manager 中添加 *Windows → Mac* 模板。Ctrl+C/V/X/Z、Home/End、Ctrl+方向键、Alt+Tab 和 Alt+F4 就会像在 Windows 上一样工作,终端和虚拟机仍保持 Mac 键位。

**有没有比 Karabiner-Elements 更简单的免费替代品?**  
日常改键的话,有。Keyboard Manager 在普通的设置窗口中提供现成模板、自定义映射录制和按应用例外,不需要配置文件,也不安装系统驱动。非常复杂的规则仍然更适合用 Karabiner-Elements。

**可以在 Mac 上用 PC 键盘吗?**  
可以。*PC keyboard on a Mac* 模板会互换左侧 Alt 和 Win,让 ⌘ 位于空格键旁,右 Alt(AltGr)仍可输入特殊字符。

**Keyboard Manager 会记录我输入的内容吗?**  
不会。它只在按键事件经过时改写,从不保存或发送。macOS 要求输入监控权限,是因为任何改键应用都必须能看到按键。

**如何更新 Tessellarium?**  
应用每天检查一次 GitHub,有新版本时会在菜单栏图标上显示圆点。点击 **Download**,然后替换“应用程序”文件夹中的应用。设置和布局都会保留。所有变更见 [更新日志](../../CHANGELOG.md)。

---

## 许可证

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium 是一个独立项目。它受到 Microsoft PowerToys FancyZones 等基于区域的窗口管理器启发,但与 Microsoft 没有关联,也未获得 Microsoft 的认可或赞助。PowerToys 和 FancyZones 是 Microsoft Corporation 的商标。macOS 是 Apple Inc. 的商标。*
