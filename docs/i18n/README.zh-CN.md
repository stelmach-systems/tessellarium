<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium:PowerToys 风格的免费 macOS 工具。Zones、Keyboard Manager、Mouse Utilities、Always On Top、PowerRename、Workspaces" width="100%">

# Tessellarium

**PowerToys 风格的免费 macOS 工具:适合大显示器和带鱼屏的窗口分区、在 Mac 上使用 Windows 快捷键、鼠标小工具、始终置顶的窗口、批量重命名文件以及应用工作区。**

免费开源 · 原生 Swift · 菜单栏应用 · 无追踪

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · **简体中文** · [한국어](README.ko.md)

[面向所有人](#面向所有人) · [面向开发者](#面向开发者) · [FAQ](#faq)

**1.5.0 新功能：** 🗂️ Workspaces:保存你工作用的应用和它们窗口的位置,然后用 Ctrl + Option + Shift + 1…9 把整组应用打开到各自的分区。至此,计划中的六个工具全部到齐。 [发布说明](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [更新日志](../../CHANGELOG.md)

</div>

---

## 面向所有人

### Tessellarium 是什么?

Tessellarium 是一款免费开源的菜单栏应用,把 **PowerToys 风格的工具带到 Mac 上**。不必为每个小需求各装一个应用,一个应用就包含多个工具(模块),只开启你需要的:把窗口排进分区、使用 Windows 快捷键、找到鼠标指针、让窗口保持置顶、一次重命名大量文件,以及用一个快捷键打开一整组应用,各就各位。

<img src="../../docs/assets/suite.svg" alt="Tessellarium 模块:Zones、Keyboard Manager、Mouse Utilities、Always On Top、PowerRename 和 Workspaces" width="100%">

| | 模块 | 作用 | 试一试 |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | 把任何显示器(尤其是带鱼屏)分成你自己的分区,并把窗口放进去。 | 按住 **Shift** 拖动窗口 |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | 重新映射按键和快捷键。**Windows → Mac** 模板让 Ctrl+C、Ctrl+V、Alt+Tab 和 Home/End 像在 PC 上一样工作。 | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | 在大屏幕上找到指针、高亮点击、显示十字准线。 | 按两次 **Ctrl** |
| 📌 | **[Always On Top](#always-on-top)** | 让窗口保持在其他窗口之上,或浮动显示它的画中画实时预览。 | 点击窗口,然后按 **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | 一次重命名大量文件:查找替换、正则表达式、编号、大小写,带实时预览和撤销。 | 在访达中选中文件,然后按 **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | 保存一组应用和它们窗口的位置,之后用一个快捷键把它们全部打开到各自的分区。 | 菜单 → **Save current windows as a workspace**,然后按 **Ctrl + Option + Shift + 1** |

### 一个应用,多种工具

- 🧰 **按需选择工具。** 每个模块都可以在设置中开关,全部集中在一个菜单栏图标下。
- 🔒 **注重隐私。** 不收集任何数据,无需账户,设置保存在一个本地文件中。
- 🌍 **英文和波兰文界面**,跟随 macOS 语言(可在设置中更改)。
- 🔔 **更新提醒**。应用每天检查一次 GitHub Releases,有新版本时会发送 macOS 通知并在菜单中显示横幅。不会自动安装任何内容,可在设置中关闭。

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

### Zones

macOS 可以把窗口放到屏幕的左半边或右半边。但在大显示器或带鱼屏上这远远不够:你需要三个、四个甚至五个区域,中间一个宽的,两侧几个窄的。Tessellarium 让你只需画一次这些区域(**区域/Zones**),之后就能瞬间把窗口放进去。

<img src="../../docs/assets/how-it-works.svg" alt="拖动窗口时按住 Shift:出现玻璃质感的区域,窗口吸附到高亮区域" width="100%">

- 🪟 **拖动吸附。** 按住 **⇧ Shift** 拖动窗口标题栏,区域随即出现;在某个区域上松开,窗口就会填满它。
- 🧩 **跨越多个区域。** 再按住 **⌘ Command** 划过多个区域,或者把窗口放到两个区域之间的空隙。
- ⌨️ **键盘操作。** 不碰鼠标即可移动、拉伸和最大化窗口。
- 🎨 **自定义布局。** 列、行、网格、宽大的专注区,或完全自由的画布。可以移动和调整区域大小,边缘会相互吸附。
- 🖥️ **每台显示器一个布局。** 带鱼屏用三列,笔记本屏幕用左右两半。在菜单栏一键切换。

<img src="../../docs/assets/layouts.svg" alt="内置模板:居中专注、三列、中间加分割两侧、四列、网格" width="100%">

### Keyboard Manager

Keyboard Manager 可以在所有应用或仅在你选择的应用中改变按键和快捷键的作用。它适合每天在 Windows 和 Mac 之间切换的人,或在 Mac 上使用 PC 键盘的人。

**三步上手**

1. 打开 *Settings → Keyboard Manager*,在某个模板(例如 **Windows → Mac**)旁点击 **Add**。
2. 允许 **输入监控**:*系统设置 → 隐私与安全性 → 输入监控 → Tessellarium*。授权后模块会自动重试。
3. 完成。Ctrl+C 复制,Home 跳到行首,Alt+Tab 切换应用。

| 模板 | 作用 |
|---|---|
| **Windows → Mac** | **Ctrl + 任意字母、数字或标点键**(带或不带 Shift)都相当于 ⌘ Cmd:Ctrl+C/V/X/Z、Ctrl+A/S/F、Ctrl+R 刷新、Ctrl+L 地址栏、Ctrl+T/W 标签页、Ctrl+Shift+T 重新打开标签页、Ctrl+Shift+N 隐私窗口等。两个例外:Ctrl+H 和 Ctrl+Q,因为 ⌘H 会隐藏、⌘Q 会退出应用。Ctrl+Y 重做。带 Ctrl + Option 的快捷键(如 Zones 的)保持不变。Home/End 和 Ctrl+Home/End 与 PC 一致;Ctrl+←/→ 按单词跳转;Ctrl+Backspace 删除一个单词;Alt+Tab 切换应用;Alt+F4 关闭窗口;单按 Win 键打开 Spotlight;Print Screen 和 Win+Shift+S 截图。终端和虚拟机保持 Mac 键位。之前添加的规则组会自动获得新的 Ctrl 规则。 |
| **Swap ⌃ and ⌘** | Control 与 Command 在所有地方互换,包括点击。让 Ctrl 像在 PC 上一样工作的最简单方法。 |
| **PC keyboard on a Mac** | 互换左侧 Alt 与 Win,让 ⌘ 像 Mac 键盘一样位于空格键旁。右 Alt(AltGr)保持不变,特殊字符照常输入。 |
| **Developer: text navigation** | 只改 PC 风格的文本移动:Home/End、Ctrl+Home/End、Ctrl+方向键和 Ctrl+Backspace。⌘ 快捷键保持 Mac 习惯。 |

- **自定义映射。** 点击 **Custom remap**,录制你按下的按键或快捷键,再录制要发送的那个,或直接禁用该键。修饰键单独轻按时也可以触发操作(单按 ⌘ 打开 Spotlight),还可以只交换键盘一侧的修饰键。
- **按应用例外。** 每个规则组都有 *Off in* 和 *Only in* 应用列表。列表中靠上的组优先。
- **注意事项。** 在密码框中 macOS 会开启安全输入并对所有应用隐藏键盘,因此映射会暂停。Caps Lock、fn/🌐 和 Touch ID 无法重新映射。规则匹配的是你实际按下的物理按键。

### Mouse Utilities

为大显示器、多显示器、演示和录屏准备的三个小工具。在 *Settings → Mouse Utilities* 中开启和调整;点击高亮和十字准线在菜单栏菜单中也有开关。

| 工具 | 作用 | 如何启动 |
|---|---|---|
| 🔦 **Find my mouse** | 让屏幕变暗,只在指针周围留下一个明亮的圆。点击、按键或 3 秒不动后消失。圆的大小和变暗程度可调。 | 按两次 **Ctrl**、晃动鼠标,或按 **Ctrl + Option + Shift + F**(PC 键盘:Ctrl + Alt + Shift + F)。在设置中选择。 |
| 🟡 **Click highlighter** | 每次点击显示彩色圆环:左键黄色,右键粉色。颜色和大小可调。 | **Ctrl + Option + Shift + H**(PC 键盘:Ctrl + Alt + Shift + H)开关。 |
| ➕ **Crosshairs** | 横跨所有屏幕、在指针处相交的线。颜色、粗细、不透明度和指针周围的间隙可调。 | **Ctrl + Option + Shift + P**(PC 键盘:Ctrl + Alt + Shift + P)开关。 |

Find my mouse 默认开启(按两次 Ctrl);点击高亮和十字准线默认关闭。这些效果不拦截点击,只在显示时存在,除辅助功能外不需要其他权限。

### Always On Top

在其他窗口里工作时,让视频通话、聊天、笔记、构建日志或视频的窗口一直可见。macOS 没有提供让应用固定其他应用窗口的公开方法,所以 Tessellarium 提供两种模式。

| 模式 | 作用 | 快捷键 |
|---|---|---|
| 📌 **On top** | 真实窗口可以正常使用。每当其他窗口来到前面,Tessellarium 就把固定的窗口重新提到最上层(可能会被遮住一瞬间)。彩色边框标出它。 | 点击窗口,然后按 **Ctrl + Option + T**(PC 键盘:Ctrl + Alt + T)。同一快捷键取消固定。 |
| 🖼️ **Live preview** | 窗口的浮动实时副本,仅供观看(画中画),位于一切之上,包括全屏应用。出现在右上角;拖动即可移动,按固定比例调整大小,悬停时显示关闭按钮,双击跳转到原窗口。 | 点击窗口,然后按 **Ctrl + Option + Shift + T**(PC 键盘:Ctrl + Alt + Shift + T)。 |

- 可以固定多个窗口。它们会列在菜单栏菜单中并带有取消固定按钮,关闭的窗口会自动移除。对已固定的窗口按另一个快捷键可切换模式。
- 按住鼠标按键时不会提升任何窗口,所以拖动和选择不会被打断。
- *Settings → Always On Top*:边框开关、颜色(默认紫色)和粗细、预览不透明度、快捷键开关。
- **Live preview** 需要 **录屏** 权限,首次使用时会请求:*系统设置 → 隐私与安全性 → 录屏与系统录音 → Tessellarium*。**On top** 只需要辅助功能权限。

### PowerRename

一次重命名几十甚至几百个文件,比如旅行照片、发票或导出的文件,并在任何改动之前看到每个新名字。

**三种开始方式**

1. 在访达中选中文件,按 **Ctrl + Option + R**(PC 键盘:Ctrl + Alt + R)。第一次使用时,macOS 会询问是否允许 Tessellarium 控制访达(它只读取选中了哪些文件)。
2. 在访达中右键 → **服务**(或 **快速操作**)→ **Rename with Tessellarium**。
3. 在 Tessellarium 菜单中选择 **Rename files…**,然后把文件拖进窗口或点击 **Add files…**。

| 选项 | 作用 |
|---|---|
| **Search for / Replace with** | 默认是普通文本。打开 **Regular expressions** 可使用模式和分组(`$1`、`$2`)。**Match case** 和 **All occurrences** 是开关。 |
| **{n}** | 在 *Replace with* 中写入 `{n}`(例如 `照片 {n}`)即可给文件编号。可选择起始值、步长和位数(001、002…)。 |
| **Apply to** | Name only、Extension only 或 Name and extension。 |
| **Case** | Unchanged、lowercase、UPPERCASE、Title Case 或 Sentence case。 |
| **Files / Folders** | 选择重命名文件、文件夹或两者。 |

- **实时预览。** 每一行显示当前名称和新名称。会冲突或 macOS 不接受的名称会被标出并跳过,因此绝不会覆盖任何东西。
- **安全重命名与撤销。** 每个文件先改成临时名称,再改成最终名称,所以互换(a → b、b → a)和只改大小写(photo.JPG → photo.jpg)都能成功。**Undo** 可还原上一次重命名。

### Workspaces

把某类工作要用的应用(例如编辑器、浏览器和聊天工具)连同每个窗口所在的显示器和分区一起保存。以后一个快捷键就能打开没运行的应用,并把每个窗口放回原处。

**使用方法**

1. 按你喜欢的方式摆好窗口,最好放进分区。
2. 在 Tessellarium 菜单中点击 **Save current windows as a workspace**(或在 *Settings → Workspaces* 中点击 **Save current windows**)。对每个可见的应用,Tessellarium 会记住它最前面的窗口:所在显示器、占用的一个或多个分区(不在分区中则记位置),以及每台显示器的分区布局。
3. 之后按 **Ctrl + Option + Shift + 1…9**(PC 键盘:Ctrl + Alt + Shift + 1…9),或在菜单中选择工作区。未运行的应用会启动,隐藏和最小化的窗口会回来,每个窗口都会移到自己的分区。

- **在 *Settings → Workspaces* 中编辑:** 重命名、上移或下移(列表中的位置就是编号 1…9)、**Add app…**、为每个应用选择位置(某个分区、**Custom position** 或 **Where the app opens it**)、**Replace with current windows** 或删除。
- **每个工作区的选项:** **Set zone layouts** 还会把每台显示器切换到保存的分区布局;**Hide other apps** 会隐藏不属于该工作区的所有应用。
- **显示器不同?** 如果保存的显示器没有连接,它的窗口会放到从左到右相同位置的显示器上。快捷键可在 *Settings → Workspaces* 中关闭。

### 更新

Tessellarium 每天匿名向 GitHub Releases 查询一次是否有新版本。有新版本时,菜单栏图标上会出现一个圆点,菜单中显示更新内容以及 **Download** 和 **Skip this version** 按钮,每个版本会收到一次 macOS 通知。不会自动下载或安装:**Download** 会打开发布页面,由你替换“应用程序”文件夹中的应用。设置和布局都会保留。可在 *Settings → General → Updates* 中关闭每日检查或通知,或点击 **Check now** 手动检查。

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

在应用中可以选择快捷键的写法:*Settings → General → Show keys as* → **Mac 名称**(Ctrl + Option + Shift + H,默认)、**Windows 名称**(Ctrl + Alt + Shift + H)或 **Mac 符号**(⌃⌥⇧H)。

| 快捷键 | 作用 |
|---|---|
| ⇧ Shift + 拖动 | 显示区域并吸附窗口 |
| ⇧ ⌘ + 拖动<br><sub>Shift + Command + 拖动 · PC: Shift + Win + 拖动</sub> | 跨越多个区域 |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | 移到上一个 / 下一个区域(最后一个区域之后移到下一台显示器) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | 把窗口拉伸到相邻区域 |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | 把窗口放进第 1–9 个区域 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | 铺满整个屏幕 |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | 打开布局编辑器 |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | 查找鼠标(Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | 开 / 关点击高亮 |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | 开 / 关十字准线 |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | 将点击的窗口置顶 / 取消置顶(Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | 窗口实时预览,位于一切之上 |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | 重命名在访达中选中的文件(PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | 打开工作区 1…9(Workspaces) |

拖动用的按键可在 *设置 → Zones* 中修改。

---

## 面向开发者

### 架构

<img src="../../docs/assets/modules.svg" alt="架构:菜单栏应用、带共享服务的模块注册表、Zones、Keyboard Manager、Mouse Utilities、Always On Top、PowerRename 和 Workspaces 模块及未来的模块" width="100%">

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

**Keyboard Manager 的工作原理**

HID 层的主动 `CGEventTap` 运行在独立线程上,所以主线程繁忙时也不会拖慢输入。每个按键事件都经过 `RemapCore`,这是一个带单元测试的纯状态机:规则匹配实际按下的物理按键;被映射的按键通过 `CGEvent(keyboardEventSource:)` 重新生成,使其字符与新按键一致;修饰键交换只改写没有被任何规则处理的事件。规则按前台应用编译,因此按应用例外在输入时没有任何开销。在密码框中 macOS 会开启安全输入并对所有 tap 隐藏按键,所以映射会在那里暂停。

**Mouse Utilities 的工作原理**

`NSEvent` 监视器只在工具需要时观察鼠标和修饰键。带单元测试的纯逻辑 `MouseLogic` 识别双击 Ctrl 和晃动鼠标,并计算十字准线。每个效果都是每块屏幕一个、无边框且不拦截点击的 `NSPanel`(`ignoresMouseEvents`),只在可见时存在,空闲时不绘制任何内容。

**Always On Top 的工作原理**

macOS 没有提供修改其他应用窗口层级的公开 API。因此 **On top** 会在其他应用激活或其他窗口来到前面时用 `AXRaise` 重新提升真实窗口,另外每秒做一次安全检查,并在按住鼠标按键时暂停。边框是一个紧贴在窗口上方、不拦截点击的 `NSPanel`。**Live preview** 通过 ScreenCaptureKit(`SCStream`,30 fps)把这个窗口实时传到一个无边框浮动面板中,该面板出现在每个空间,包括全屏空间。固定按 `CGWindowID` 识别,所以关闭的窗口会自动移除。

**PowerRename 的工作原理**

纯逻辑、带单元测试的 `RenameEngine` 计算每个新名称(查找替换或 `NSRegularExpression`、`{n}` 计数器、大小写、文件名与扩展名分离),并按文件夹检查冲突。应用分两步:每一项先改成隐藏的临时名称,再改成最终名称,并从最深的路径开始,这样重命名文件夹不会破坏其中的路径;出错时会改回原名。访达中的选择通过一个小的 Apple Event(自动化权限)获取,服务在 `Info.plist`(`NSServices`)中声明。

**Workspaces 的工作原理**

保存时,Tessellarium 通过辅助功能 API 读取每个运行中应用最前面的标准窗口,并把它的边框转换为位置:它在当前 Zones 布局中占用的分区,或相对于屏幕可见区域的位置。纯逻辑、带单元测试的 `WorkspacePlanner` 负责这个匹配并选择目标显示器(已保存的 ID,否则从左到右相同序号,否则第一台)。`WorkspaceRunner` 用 `NSWorkspace` 启动缺少的应用并取消隐藏,最多等待 10 秒出现窗口,把它从程序坞恢复,再用 `AXUIElement` 设置边框,与 Zones 吸附窗口的方式相同。工作区和其他设置保存在同一个 JSON 中。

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
| 测试 | 115 个单元测试和性能测试 |

### 隐私与安全

- 无分析,无遥测。唯一的网络请求是每天一次的匿名 GitHub Releases 新版本检查(可在设置中关闭)。
- 设置文件:`~/Library/Application Support/Tessellarium/settings.json`。
- 辅助功能权限仅用于读取和设置窗口的位置与大小。
- Keyboard Manager 需要 **输入监控** 权限才能看到按键。它只在按键经过时改写,从不保存、记录或发送你输入的内容。
- Mouse Utilities 不需要额外权限。效果不拦截点击,只显示在你的屏幕上,不记录任何内容。
- Always On Top:实时预览只为在你的屏幕上显示你选的那个窗口而使用录屏权限,不保存也不发送任何内容。**On top** 模式只需要辅助功能权限。
- PowerRename 只重命名你添加的文件,并会先显示每个新名称。为读取访达中的选择,它会请求一次针对访达的 **自动化** 权限(*系统设置 → 隐私与安全性 → 自动化*)。
- Workspaces 使用与 Zones 相同的辅助功能权限。工作区只保存应用 ID 和名称、显示器 ID 以及窗口位置,存放在你本地的设置文件中。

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

**如何在大显示器或带鱼屏上找到鼠标指针?**  
按两次 Ctrl。Mouse Utilities 会让屏幕变暗,并在指针周围显示一个明亮的圆。也可以晃动鼠标或按 Ctrl + Option + Shift + F(PC 键盘:Ctrl + Alt + Shift + F)。

**在 Mac 上录屏或演示时如何高亮鼠标点击?**  
用 Ctrl + Option + Shift + H 或在菜单中开启点击高亮。每次点击都会显示彩色圆环:左键黄色,右键粉色。

**应用能用 Windows 按键名称显示快捷键吗?**  
可以。在 *Settings → General → Show keys as* 中选择 Windows 名称(Ctrl、Alt、Win)、Mac 名称(Ctrl、Option、Cmd)或 Mac 符号(⌃ ⌥ ⌘)。

**如何在 Mac 上让窗口始终置顶?**  
点击窗口并按 Ctrl + Option + T(PC 键盘:Ctrl + Alt + T)。每当有东西遮住它,Always On Top 都会把它提回其他窗口之上,并用彩色边框标出。按同一快捷键取消置顶。

**macOS 上能让任意窗口画中画吗?**  
可以。在窗口上按 Ctrl + Option + Shift + T,它的实时预览就会浮在一切之上,包括全屏应用。预览仅供观看;双击可跳转到原窗口。需要录屏权限。

**如何在 Mac 上一次重命名多个文件?**  
在访达中选中文件,按 Ctrl + Option + R(PC 键盘:Ctrl + Alt + R)。PowerRename 会带着这些文件打开;输入要查找的内容和替换内容,检查预览,然后点击 **Rename**。**Undo** 可恢复原来的名称。

**有支持正则表达式和编号的 macOS 版 PowerRename 吗?**  
有。Tessellarium 的 PowerRename 支持带分组($1、$2)的正则表达式、可设起始值/步长/位数的 `{n}` 编号、大小写转换以及只改文件名或只改扩展名,并提供会跳过冲突的实时预览。

**如何在 Mac 上用一个快捷键打开一组应用?**  
摆好窗口后,在 Tessellarium 菜单中点击 **Save current windows as a workspace**。按 Ctrl + Option + Shift + 1(PC 键盘:Ctrl + Alt + Shift + 1)打开第一个工作区:缺少的应用会启动,每个窗口都会回到自己的分区。

**有 macOS 版的 PowerToys Workspaces 吗?**  
有。Tessellarium 的 Workspaces 模块会把应用连同显示器和分区一起保存,并用一个快捷键恢复(最多九个工作区)。它与 Zones 布局配合使用,缺少显示器时也能妥善处理。

---

## 许可证

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium 是一个独立项目。它受到 Microsoft PowerToys FancyZones 等基于区域的窗口管理器启发,但与 Microsoft 没有关联,也未获得 Microsoft 的认可或赞助。PowerToys 和 FancyZones 是 Microsoft Corporation 的商标。macOS 是 Apple Inc. 的商标。*
