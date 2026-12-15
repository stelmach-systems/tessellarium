<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: PowerToys 스타일의 무료 macOS 도구. Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

# Tessellarium

**PowerToys 스타일의 무료 macOS 도구: 큰 모니터와 울트라와이드를 위한 창 영역, Mac에서 쓰는 Windows 단축키, 마우스 도우미, 항상 위에 있는 창, 파일 일괄 이름 바꾸기, 앱 작업 공간.**

무료 오픈 소스 · 네이티브 Swift · 메뉴 막대 앱 · 추적 없음

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · **한국어**

[모두를 위해](#모두를-위해) · [개발자를 위해](#개발자를-위해) · [FAQ](#faq)

**1.5.0 새 기능:** 🗂️ Workspaces: 작업에 쓰는 앱과 창 위치를 저장하고, Ctrl + Option + Shift + 1…9로 묶음 전체를 영역에 엽니다. 이로써 계획한 여섯 가지 도구가 모두 갖춰졌습니다. [릴리스 노트](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.5.0) · [변경 기록](../../CHANGELOG.md)

</div>

---

## 모두를 위해

### Tessellarium란?

Tessellarium은 **PowerToys 스타일의 도구를 Mac으로 가져오는** 무료 오픈 소스 메뉴 막대 앱입니다. 작은 기능마다 앱을 따로 설치하는 대신, 여러 도구(모듈)가 든 앱 하나에서 필요한 것만 켜면 됩니다. 창을 영역에 배치하고, Windows 단축키를 쓰고, 마우스 포인터를 찾고, 창을 항상 위에 두고, 여러 파일의 이름을 한 번에 바꾸고, 단축키 하나로 앱 묶음 전체를 각자 자리에 열 수 있습니다.

<img src="../../docs/assets/suite.svg" alt="Tessellarium 모듈: Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces" width="100%">

| | 모듈 | 하는 일 | 사용해 보기 |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | 어떤 모니터든, 특히 울트라와이드를 나만의 영역으로 나누고 창을 배치합니다. | **Shift**를 누른 채 창 드래그 |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | 키와 단축키를 다시 지정합니다. **Windows → Mac** 템플릿으로 Ctrl+C, Ctrl+V, Alt+Tab, Home/End가 PC처럼 동작합니다. | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | 큰 화면에서 포인터를 찾고, 클릭을 강조하고, 십자선을 보여 줍니다. | **Ctrl** 두 번 누르기 |
| 📌 | **[Always On Top](#always-on-top)** | 창을 다른 창 위에 두거나 PIP 라이브 미리 보기를 띄웁니다. | 창을 클릭하고 **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | 여러 파일의 이름을 한 번에 바꿉니다: 찾아 바꾸기, 정규 표현식, 번호 매기기, 대소문자, 실시간 미리 보기와 실행 취소. | Finder에서 파일을 선택한 뒤 **Ctrl + Option + R** |
| 🗂️ | **[Workspaces](#workspaces)** | 앱 묶음과 창 위치를 저장하고, 단축키 하나로 모두 각자의 영역에 엽니다. | 메뉴 → **Save current windows as a workspace**, 그다음 **Ctrl + Option + Shift + 1** |

### 앱 하나, 여러 도구

- 🧰 **원하는 도구만.** 모든 모듈은 설정에서 켜고 끌 수 있고, 메뉴 막대 아이콘 하나에 모여 있습니다.
- 🔒 **개인정보 보호.** 아무것도 수집하지 않고 계정도 필요 없으며, 설정은 로컬 파일 하나에 저장합니다.
- 🌍 **영어 및 폴란드어 인터페이스**, macOS 언어를 따릅니다(설정에서 변경 가능).
- 🔔 **업데이트 알림.** 하루에 한 번 GitHub Releases를 확인하고, 새 버전이 나오면 macOS 알림과 메뉴 배너로 알려 줍니다. 자동으로 설치되지 않으며 설정에서 끌 수 있습니다.

### 설치

> 요구 사항: macOS 14 Sonoma 이상(Apple 실리콘 또는 Intel).

[Releases](https://github.com/stelmach-systems/tessellarium/releases)에서 최신 `Tessellarium-x.y.z.zip`을 받아 압축을 풀고 **Tessellarium.app**을 응용 프로그램으로 드래그하세요. 서명은 되어 있지만 Apple 공증은 받지 않았으므로, 처음에는 마우스 오른쪽 버튼으로 클릭해 **열기**를 선택하세요(또는 시스템 설정 → 개인정보 보호 및 보안 → **그래도 열기**). 직접 빌드하려면 2분이면 됩니다:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

처음 실행할 때 **손쉬운 사용** 권한을 허용하세요: *시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용 → Tessellarium*. macOS는 다른 앱의 창을 움직이는 모든 앱에 이 권한을 요구합니다.

### Zones

macOS는 창을 화면의 왼쪽이나 오른쪽 절반에 놓을 수 있습니다. 하지만 큰 모니터나 울트라와이드에서는 부족합니다. 가운데에 넓은 영역, 양옆에 좁은 영역처럼 세 개, 네 개, 다섯 개의 영역이 필요하죠. Tessellarium로 이런 영역(**존**)을 한 번만 그려 두면 창을 즉시 넣을 수 있습니다.

<img src="../../docs/assets/how-it-works.svg" alt="창을 드래그할 때 Shift를 누르면 유리 질감의 존이 나타나고 창이 강조된 존에 맞춰집니다" width="100%">

- 🪟 **드래그로 스냅.** **⇧ Shift**를 누른 채 제목 막대로 창을 드래그하세요. 존이 나타나고, 원하는 존 위에서 놓으면 창이 그 존을 채웁니다.
- 🧩 **여러 존에 걸치기.** **⌘ Command**도 함께 누르고 여러 존을 지나가거나, 두 존 사이의 틈에 창을 놓으세요.
- ⌨️ **키보드로 조작.** 마우스 없이 창을 이동하고, 늘리고, 화면을 채울 수 있습니다.
- 🎨 **나만의 레이아웃.** 열, 행, 그리드, 넓은 집중 영역 또는 완전히 자유로운 캔버스. 존을 이동하고 크기를 조절하면 가장자리가 서로 붙습니다.
- 🖥️ **모니터마다 다른 레이아웃.** 울트라와이드는 세 열, 노트북 화면은 두 칸. 메뉴 막대에서 한 번의 클릭으로 전환하세요.

<img src="../../docs/assets/layouts.svg" alt="기본 템플릿: 가운데 집중, 세 열, 가운데와 분할된 양옆, 네 열, 그리드" width="100%">

### Keyboard Manager

Keyboard Manager는 모든 앱 또는 선택한 앱에서만 키와 단축키의 동작을 바꿉니다. 매일 Windows와 Mac을 오가는 사람이나 Mac에 PC 키보드를 연결해 쓰는 사람을 위한 기능입니다.

**세 단계로 시작하기**

1. *Settings → Keyboard Manager*를 열고 템플릿(예: **Windows → Mac**) 옆의 **Add**를 클릭합니다.
2. **입력 모니터링**을 허용합니다: *시스템 설정 → 개인정보 보호 및 보안 → 입력 모니터링 → Tessellarium*. 권한이 허용되면 모듈이 자동으로 다시 시도합니다.
3. 끝입니다. Ctrl+C로 복사하고, Home으로 줄 처음으로 가고, Alt+Tab으로 앱을 전환합니다.

| 템플릿 | 하는 일 |
|---|---|
| **Windows → Mac** | **Ctrl + 아무 글자, 숫자, 문장 부호 키**가 Shift 여부와 상관없이 ⌘ Cmd처럼 동작합니다: Ctrl+C/V/X/Z, Ctrl+A/S/F, Ctrl+R 새로 고침, Ctrl+L 주소창, Ctrl+T/W 탭, Ctrl+Shift+T 탭 다시 열기, Ctrl+Shift+N 비공개 창 등. 예외는 Ctrl+H와 Ctrl+Q입니다(⌘H는 앱 가리기, ⌘Q는 앱 종료). Ctrl+Y는 다시 실행. Ctrl + Option 단축키(Zones 등)는 그대로입니다. Home/End와 Ctrl+Home/End는 PC와 같고, Ctrl+←/→는 단어 단위 이동, Ctrl+Backspace는 단어 삭제, Alt+Tab은 앱 전환, Alt+F4는 창 닫기, Win 키 단독은 Spotlight, Print Screen과 Win+Shift+S는 스크린샷입니다. 터미널과 가상 머신은 Mac 배열을 유지합니다. 이전에 추가한 세트에도 새 Ctrl 규칙이 자동으로 적용됩니다. |
| **Swap ⌃ and ⌘** | Control과 Command를 클릭을 포함해 어디서나 맞바꿉니다. Ctrl을 PC처럼 쓰는 가장 간단한 방법입니다. |
| **PC keyboard on a Mac** | 왼쪽 Alt와 Win을 맞바꿔 Mac 키보드처럼 ⌘가 스페이스 바 옆에 오게 합니다. 오른쪽 Alt(AltGr)는 그대로라 특수 문자는 전처럼 입력됩니다. |
| **Developer: text navigation** | PC 방식의 텍스트 이동만: Home/End, Ctrl+Home/End, Ctrl+화살표, Ctrl+Backspace. ⌘ 단축키는 Mac 그대로입니다. |

- **나만의 키 매핑.** **Custom remap**을 클릭해 누르는 키나 단축키를 녹화하고, 대신 보낼 키를 녹화하거나 키를 끕니다. 보조 키를 단독으로 눌렀을 때의 동작(⌘ 단독으로 Spotlight)이나 키보드 한쪽에서만 보조 키를 바꾸는 것도 가능합니다.
- **앱별 예외.** 규칙 세트마다 *Off in*과 *Only in* 앱 목록이 있습니다. 목록에서 위에 있는 세트가 우선합니다.
- **알아 두면 좋은 점.** 암호 입력란에서는 macOS가 보안 입력을 켜고 모든 앱에서 키보드를 숨기므로 매핑이 잠시 멈춥니다. Caps Lock, fn/🌐, Touch ID는 다시 지정할 수 없습니다. 규칙은 실제로 누른 물리 키에 적용됩니다.

### Mouse Utilities

큰 모니터나 여러 모니터, 프레젠테이션, 화면 녹화를 위한 작은 도구 세 가지입니다. *Settings → Mouse Utilities*에서 켜고 조정하세요. 클릭 강조와 십자선은 메뉴 막대 메뉴에도 스위치가 있습니다.

| 도구 | 하는 일 | 실행 방법 |
|---|---|---|
| 🔦 **Find my mouse** | 화면을 어둡게 하고 포인터 주위에 밝은 원을 남깁니다. 클릭, 키 입력 또는 3초 동안 움직이지 않으면 사라집니다. 원 크기와 어둡기는 조정할 수 있습니다. | **Ctrl**을 두 번 누르거나, 마우스를 흔들거나, **Ctrl + Option + Shift + F**(PC 키보드: Ctrl + Alt + Shift + F)를 누릅니다. 설정에서 선택합니다. |
| 🟡 **Click highlighter** | 클릭할 때마다 색 링: 왼쪽 버튼은 노란색, 오른쪽은 분홍색. 색과 크기는 조정할 수 있습니다. | **Ctrl + Option + Shift + H**(PC 키보드: Ctrl + Alt + Shift + H)로 켜고 끕니다. |
| ➕ **Crosshairs** | 모든 화면을 가로질러 포인터에서 만나는 선. 색, 두께, 불투명도, 포인터 주위 간격을 조정할 수 있습니다. | **Ctrl + Option + Shift + P**(PC 키보드: Ctrl + Alt + Shift + P)로 켜고 끕니다. |

Find my mouse는 처음부터 켜져 있습니다(Ctrl 두 번). 클릭 강조와 십자선은 꺼진 상태로 시작합니다. 효과는 클릭을 통과시키고, 보이는 동안에만 존재하며, 손쉬운 사용 외의 권한은 필요 없습니다.

### Always On Top

다른 창에서 작업하는 동안 화상 통화, 채팅, 메모, 빌드 로그, 동영상 창을 계속 보이게 합니다. macOS에는 앱이 다른 앱의 창을 고정할 공개 방법이 없어서 Tessellarium은 두 가지 모드를 제공합니다.

| 모드 | 하는 일 | 단축키 |
|---|---|---|
| 📌 **On top** | 실제 창은 그대로 사용할 수 있습니다. 다른 창이 앞으로 올 때마다 Tessellarium이 고정된 창을 다시 맨 위로 올립니다(아주 잠깐 가려질 수 있습니다). 색 테두리로 표시됩니다. | 창을 클릭한 뒤 **Ctrl + Option + T**(PC 키보드: Ctrl + Alt + T). 같은 단축키로 해제합니다. |
| 🖼️ **Live preview** | 창의 보기 전용 라이브 복사본(PIP)을 전체 화면 앱을 포함한 모든 것 위에 띄웁니다. 오른쪽 위에 나타나며, 드래그로 이동, 비율을 유지한 크기 조절, 포인터를 올리면 닫기 버튼, 이중 클릭하면 원래 창으로 이동합니다. | 창을 클릭한 뒤 **Ctrl + Option + Shift + T**(PC 키보드: Ctrl + Alt + Shift + T). |

- 여러 창을 고정할 수 있습니다. 메뉴 막대 메뉴에 해제 버튼과 함께 표시되고, 닫힌 창은 자동으로 사라집니다. 고정된 창에서 다른 단축키를 누르면 모드가 바뀝니다.
- 마우스 버튼을 누르고 있는 동안에는 아무것도 올리지 않아 드래그와 선택이 끊기지 않습니다.
- *Settings → Always On Top*: 테두리 켜기/끄기, 색(기본 보라색)과 두께, 미리 보기 불투명도, 단축키 켜기/끄기.
- **Live preview**에는 **화면 기록** 권한이 필요하며 처음 사용할 때 요청됩니다: *시스템 설정 → 개인정보 보호 및 보안 → 화면 및 시스템 오디오 녹음 → Tessellarium*. **On top**은 손쉬운 사용 권한만 있으면 됩니다.

### PowerRename

여행 사진, 청구서, 내보낸 파일처럼 수십, 수백 개의 파일 이름을 한 번에 바꾸고, 바뀌기 전에 새 이름을 모두 확인하세요.

**시작하는 세 가지 방법**

1. Finder에서 파일을 선택하고 **Ctrl + Option + R**(PC 키보드: Ctrl + Alt + R)을 누릅니다. 처음에는 Tessellarium이 Finder를 제어해도 되는지 macOS가 묻습니다(선택된 파일만 읽습니다).
2. Finder에서 오른쪽 클릭 → **서비스**(또는 **빠른 동작**) → **Rename with Tessellarium**.
3. Tessellarium 메뉴 → **Rename files…**를 고른 뒤 파일을 창으로 끌어오거나 **Add files…**를 클릭합니다.

| 옵션 | 하는 일 |
|---|---|
| **Search for / Replace with** | 기본은 일반 텍스트입니다. **Regular expressions**를 켜면 패턴과 그룹(`$1`, `$2`)을 쓸 수 있습니다. **Match case**와 **All occurrences**는 스위치입니다. |
| **{n}** | *Replace with*에 `{n}`을 넣으면(예: `사진 {n}`) 파일에 번호가 붙습니다. 시작 값, 간격, 자릿수(001, 002…)를 고를 수 있습니다. |
| **Apply to** | Name only, Extension only 또는 Name and extension. |
| **Case** | Unchanged, lowercase, UPPERCASE, Title Case 또는 Sentence case. |
| **Files / Folders** | 파일, 폴더 또는 둘 다의 이름을 바꿀지 고릅니다. |

- **실시간 미리 보기.** 각 행에 현재 이름과 새 이름이 표시됩니다. 겹치거나 macOS가 허용하지 않는 이름은 표시되고 건너뛰므로 아무것도 덮어쓰지 않습니다.
- **안전한 이름 바꾸기와 실행 취소.** 각 파일은 먼저 임시 이름을 거쳐 최종 이름이 되므로 맞바꾸기(a → b, b → a)와 대소문자만 바꾸기(photo.JPG → photo.jpg)도 됩니다. **Undo**로 마지막 이름 바꾸기를 되돌립니다.

### Workspaces

편집기, 브라우저, 채팅처럼 한 가지 작업에 쓰는 앱을 각 창의 모니터와 영역과 함께 저장하세요. 나중에 단축키 하나로 실행되지 않은 앱을 열고 모든 창을 제자리로 돌려놓습니다.

**사용 방법**

1. 창을 원하는 대로 배치합니다. Zones 영역에 넣는 것이 가장 좋습니다.
2. Tessellarium 메뉴에서 **Save current windows as a workspace**를 클릭합니다(*Settings → Workspaces*의 **Save current windows**도 가능). 보이는 앱마다 맨 앞 창의 모니터, 차지한 영역(영역에 없으면 위치), 각 모니터의 영역 레이아웃을 기억합니다.
3. 나중에 **Ctrl + Option + Shift + 1…9**(PC 키보드: Ctrl + Alt + Shift + 1…9)를 누르거나 메뉴에서 작업 공간을 고릅니다. 실행되지 않은 앱이 열리고, 숨겨지거나 최소화된 창이 돌아오며, 모든 창이 제 영역으로 이동합니다.

- **편집(*Settings → Workspaces*):** 이름 바꾸기, 위아래로 옮기기(목록 순서가 번호 1…9), **Add app…**, 앱마다 위치 선택(영역, **Custom position** 또는 **Where the app opens it**), **Replace with current windows**, 삭제.
- **작업 공간별 옵션:** **Set zone layouts**는 각 모니터를 저장한 영역 레이아웃으로도 바꿉니다. **Hide other apps**는 작업 공간에 없는 앱을 모두 숨깁니다.
- **모니터 구성이 다르다면?** 저장한 모니터가 연결되어 있지 않으면 그 창은 왼쪽에서 오른쪽으로 같은 위치에 있는 모니터로 갑니다. 단축키는 *Settings → Workspaces*에서 끌 수 있습니다.

### 업데이트

Tessellarium은 하루에 한 번 GitHub Releases에 익명으로 새 버전이 있는지 묻습니다. 새 버전이 있으면 메뉴 막대 아이콘에 점이 표시되고, 메뉴에 변경 사항과 **Download**, **Skip this version** 버튼이 나타나며, 버전마다 macOS 알림이 한 번 옵니다. 자동으로 내려받거나 설치하지 않습니다. **Download**를 누르면 릴리스 페이지가 열리고, 응용 프로그램 폴더의 앱을 직접 교체하면 됩니다. 설정과 레이아웃은 그대로 유지됩니다. 매일 확인과 알림을 끄거나 **Check now**로 직접 확인하려면 *Settings → General → Updates*로 가세요.

### 키보드 단축키

기호는 Mac 키 이름입니다. 각각의 뜻과 Windows(PC) 키보드에서 해당하는 키는 다음과 같습니다:

| 기호 | Mac 키 | PC 키보드 |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

*PC keyboard on a Mac* 템플릿을 쓰면 왼쪽 Alt와 Win이 바뀌어 스페이스 바 옆 키가 ⌘가 됩니다.

앱에서 단축키 표기 방식을 고를 수 있습니다: *Settings → General → Show keys as* → **Mac 이름**(Ctrl + Option + Shift + H, 기본), **Windows 이름**(Ctrl + Alt + Shift + H), **Mac 기호**(⌃⌥⇧H).

| 단축키 | 동작 |
|---|---|
| ⇧ Shift + 드래그 | 존을 표시하고 창을 스냅 |
| ⇧ ⌘ + 드래그<br><sub>Shift + Command + 드래그 · PC: Shift + Win + 드래그</sub> | 여러 존에 걸치기 |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | 이전 / 다음 존으로 이동(마지막 존 다음에는 다음 모니터로) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | 창을 옆 존까지 늘리기 |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | 창을 1–9번 존에 배치 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | 화면 전체 채우기 |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | 레이아웃 편집기 열기 |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | 마우스 찾기(Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | 클릭 강조 켜기 / 끄기 |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | 십자선 켜기 / 끄기 |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | 클릭한 창을 맨 위에 고정 / 해제(Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | 모든 것 위에 창 라이브 미리 보기 |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Finder에서 선택한 파일 이름 바꾸기(PowerRename) |
| ⌃ ⌥ ⇧ 1…9<br><sub>Control + Option + Shift + 1…9 · PC: Ctrl + Alt + Shift + 1…9</sub> | 작업 공간 1…9 열기(Workspaces) |

드래그 키는 *설정 → Zones*에서 바꿀 수 있습니다.

---

## 개발자를 위해

### 아키텍처

<img src="../../docs/assets/modules.svg" alt="아키텍처: 메뉴 막대 앱, 공유 서비스를 갖춘 모듈 레지스트리, Zones, Keyboard Manager, Mouse Utilities, Always On Top, PowerRename, Workspaces 모듈과 향후 모듈" width="100%">

Tessellarium는 **Swift 5.9, SwiftUI, AppKit**으로 만든 네이티브 메뉴 막대 앱이며 Swift Package로 빌드됩니다. 도구 모음으로 설계되어, 각 도구는 공통 코어(설정, 권한, 단축키, UI 키트)에 연결되는 **모듈**입니다.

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

**Keyboard Manager의 동작 방식**

HID 수준의 활성 `CGEventTap`이 별도 스레드에서 실행되므로 메인 스레드가 바빠도 타이핑이 느려지지 않습니다. 모든 키 이벤트는 단위 테스트가 있는 순수 상태 기계인 `RemapCore`를 거칩니다. 규칙은 실제로 누른 물리 키와 일치하고, 다시 지정된 키는 `CGEvent(keyboardEventSource:)`로 새로 만들어져 문자도 새 키와 맞으며, 보조 키 교환은 어떤 규칙도 가져가지 않은 이벤트만 바꿉니다. 규칙은 앞쪽 앱별로 컴파일되므로 앱별 예외는 타이핑 중 비용이 없습니다. 암호 입력란에서는 macOS가 보안 입력을 켜고 모든 tap에서 키를 숨기므로 그곳에서는 매핑이 멈춥니다.

**Mouse Utilities의 동작 방식**

`NSEvent` 모니터는 도구가 필요로 할 때만 마우스와 보조 키를 지켜봅니다. 단위 테스트가 있는 순수 로직 `MouseLogic`이 Ctrl 두 번 누르기와 마우스 흔들기를 감지하고 십자선을 계산합니다. 각 효과는 화면마다 하나씩 있는 테두리 없는, 클릭을 통과시키는 `NSPanel`(`ignoresMouseEvents`)이며 보이는 동안에만 존재하므로 대기 중에는 아무것도 그리지 않습니다.

**Always On Top의 동작 방식**

macOS는 다른 앱 창의 레벨을 바꾸는 공개 API를 제공하지 않습니다. 그래서 **On top**은 다른 앱이 활성화되거나 다른 창이 앞으로 올 때마다 `AXRaise`로 실제 창을 다시 올리고, 1초마다 안전 확인을 하며, 마우스 버튼이 눌려 있는 동안에는 멈춥니다. 테두리는 창 바로 위에 놓인, 클릭을 통과시키는 `NSPanel`입니다. **Live preview**는 그 창 하나를 ScreenCaptureKit(`SCStream`, 30 fps)으로 전체 화면을 포함한 모든 Space에 나타나는 테두리 없는 플로팅 패널에 보냅니다. 고정은 `CGWindowID`로 구분하므로 닫힌 창은 자동으로 빠집니다.

**PowerRename 작동 방식**

단위 테스트를 거친 순수 로직 `RenameEngine`이 새 이름을 각각 계산하고(찾아 바꾸기 또는 `NSRegularExpression`, `{n}` 카운터, 대소문자, 이름과 확장자 분리) 폴더별로 충돌을 확인합니다. 적용은 두 단계입니다. 각 항목은 먼저 숨겨진 임시 이름으로, 그다음 최종 이름으로 바뀌며, 가장 깊은 경로부터 처리하므로 폴더 이름을 바꿔도 그 안의 경로가 깨지지 않습니다. 실패하면 원래 이름으로 되돌립니다. Finder 선택은 작은 Apple Event(자동화 권한)로 가져오고, 서비스는 `Info.plist`(`NSServices`)에 선언되어 있습니다.

**Workspaces 작동 방식**

저장할 때 Tessellarium은 손쉬운 사용 API로 실행 중인 각 앱의 맨 앞 표준 창을 읽고, 그 프레임을 배치로 바꿉니다. 현재 Zones 레이아웃에서 차지한 영역이거나, 화면의 보이는 영역에 대한 상대 위치입니다. 단위 테스트를 거친 순수 로직 `WorkspacePlanner`가 이 매칭과 대상 모니터 선택(저장한 ID, 없으면 왼쪽부터 같은 순서, 없으면 첫 번째)을 맡습니다. `WorkspaceRunner`는 없는 앱을 `NSWorkspace`로 실행해 표시하고, 창을 최대 10초 기다린 뒤 Dock에서 되살리고 `AXUIElement`로 프레임을 설정합니다. Zones가 창을 맞추는 방식과 같습니다. 작업 공간은 다른 설정과 같은 JSON에 저장됩니다.

**Zones의 동작 방식**

1. 수신 전용 `CGEventTap`이 왼쪽 버튼 드래그를 감시합니다. 첫 이벤트에서 `AXUIElementCopyElementAtPosition`으로 커서 아래의 창을 찾고, 크기 조절이나 텍스트 선택이 아니라 실제로 창이 움직이는지 확인합니다.
2. 보조 키를 누르는 동안 커서를 캐시된 존 사각형과 비교하고, 클릭이 통과되는 `NSPanel`이 `NSVisualEffectView` 블러로 존을 그립니다.
3. 버튼을 놓으면 `AXUIElementSetAttributeValue`로 창의 크기와 위치를 설정합니다(크기 → 위치 → 크기 순서로 모니터 간 이동도 처리).
4. 존은 화면 사용 가능 영역의 비율(0…1)로 저장되므로 하나의 레이아웃이 모든 해상도에 맞습니다. 레이아웃은 디스플레이 UUID별로 지정됩니다.

**모듈 추가**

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

### 빌드, 테스트, 벤치마크

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh`는 안정적인 로컬 서명 ID가 있으면 그것으로 서명하므로 다시 빌드해도 손쉬운 사용 권한이 유지됩니다. 없으면 애드혹 서명을 합니다. `SIGN_IDENTITY`로 지정할 수 있습니다. `--bench`는 드래그 처리를 6 000번 실행하고 JSON을 출력합니다.

### 성능(Apple 실리콘, release 빌드)

| 지표 | 결과 |
|---|---|
| 유휴 시 CPU | 0 %(권한 부여 후 폴링 없음) |
| 유휴 시 메모리 | 약 30 MB |
| 드래그 이벤트당 존 판정 | 약 0.2 µs(120 Hz 한 프레임은 8 300 µs) |
| 이벤트 하나의 전체 처리 | 0.003–0.03 ms |
| 강조 변경 시 오버레이 다시 그리기 | 약 1 ms |
| 앱 코드의 누수(`leaks --atExit`) | 0 |
| 테스트 | 단위 및 성능 테스트 115개 |

### 개인정보 보호 및 보안

- 분석과 원격 측정이 없습니다. 네트워크 연결은 새 버전 확인을 위한 하루 한 번의 익명 GitHub Releases 요청뿐이며, 설정에서 끌 수 있습니다.
- 설정 파일: `~/Library/Application Support/Tessellarium/settings.json`.
- 손쉬운 사용 권한은 창의 위치와 크기를 읽고 설정하는 데만 사용됩니다.
- Keyboard Manager는 키 입력을 보기 위해 **입력 모니터링** 권한이 필요합니다. 키를 지나가는 순간에 바꿀 뿐이며, 입력한 내용을 저장하거나 기록하거나 전송하지 않습니다.
- Mouse Utilities는 추가 권한이 필요 없습니다. 효과는 클릭을 통과시키고, 내 화면에만 보이며, 아무것도 기록하지 않습니다.
- Always On Top: 라이브 미리 보기는 선택한 창 하나를 내 화면에 보여 주기 위해서만 화면 기록 권한을 사용합니다. 아무것도 저장하거나 전송하지 않습니다. **On top** 모드는 손쉬운 사용 권한만 필요합니다.
- PowerRename은 직접 추가한 파일만 이름을 바꾸고, 바꾸기 전에 새 이름을 모두 보여 줍니다. Finder 선택을 읽기 위해 Finder에 대한 **자동화** 권한을 한 번 요청합니다(*시스템 설정 → 개인정보 보호 및 보안 → 자동화*).
- Workspaces는 Zones와 같은 손쉬운 사용 권한을 씁니다. 작업 공간에는 앱 ID와 이름, 모니터 ID, 창 위치만 로컬 설정 파일에 저장됩니다.

### 기여하기

이슈와 풀 리퀘스트를 환영합니다. 풀 리퀘스트 전에 `swift test`를 실행해 주세요.

---

## FAQ

**Mac에서 창을 사용자 지정 존에 스냅하려면?**  
Tessellarium를 설치하고 손쉬운 사용 권한을 허용한 뒤 ⇧ Shift를 누른 채 창을 드래그하세요. 레이아웃은 편집기(⌃⌥E = Control+Option+E)에서 고르거나 만들 수 있습니다.

**macOS용 FancyZones 대안이 있나요?**  
네. Tessellarium는 드래그 스냅과 여러 존 걸치기를 지원하는 사용자 지정 존 레이아웃이라는 같은 아이디어를 네이티브 무료 오픈 소스 Mac 앱으로 제공합니다.

**49인치 울트라와이드 모니터를 세 개 이상의 영역으로 나누려면?**  
*가운데 집중* 또는 *3 / 4 열* 템플릿을 고르거나 직접 레이아웃을 그린 다음, 메뉴 막대에서 그 모니터에 지정하세요.

**Rectangle, Magnet, Moom, Loop와 무엇이 다른가요?**  
모두 훌륭한 도구로, 주로 절반이나 3분의 1 같은 미리 정한 위치를 중심으로 만들어졌습니다. Tessellarium는 모니터별 나만의 존 레이아웃, 시각적 편집기, 드래그 앤 드롭 스냅을 중심으로 만들어졌으며, 이는 큰 화면과 울트라와이드에서 가장 중요합니다.

**여러 모니터에서도 작동하나요?**  
네. 디스플레이마다 레이아웃이 있고, ⌃⌥←/→ (Control+Option+←/→)는 마지막 존 다음에 창을 다음 모니터로 옮깁니다.

**데이터를 수집하나요?**  
아니요. 최신 버전 번호를 묻는 하루 한 번의 익명 GitHub 요청만 보내며, 이것도 끌 수 있습니다.

**Mac에서 Windows 키보드 단축키를 쓰려면?**  
Keyboard Manager에서 *Windows → Mac* 템플릿을 추가하세요. Ctrl+C/V/X/Z, Home/End, Ctrl+화살표, Alt+Tab, Alt+F4가 Windows처럼 동작하고, 터미널과 가상 머신은 Mac 배열을 유지합니다.

**Karabiner-Elements보다 간단한 무료 대안이 있나요?**  
일상적인 키 매핑이라면 있습니다. Keyboard Manager는 설정 파일이나 시스템 드라이버 없이, 일반 설정 창에서 준비된 템플릿, 나만의 매핑 녹화, 앱별 예외를 제공합니다. 아주 복잡한 규칙에는 여전히 Karabiner-Elements가 적합합니다.

**Mac에서 PC 키보드를 쓸 수 있나요?**  
네. *PC keyboard on a Mac* 템플릿이 왼쪽 Alt와 Win을 바꿔 ⌘를 스페이스 바 옆에 두고, 오른쪽 Alt(AltGr)로는 계속 특수 문자를 입력할 수 있습니다.

**Keyboard Manager가 입력 내용을 기록하나요?**  
아니요. 키 이벤트를 지나가는 순간에 바꿀 뿐 저장하거나 전송하지 않습니다. 키를 다시 지정하는 앱은 모두 키 입력을 봐야 하므로 macOS가 입력 모니터링 권한을 요청합니다.

**Tessellarium은 어떻게 업데이트하나요?**  
앱이 하루에 한 번 GitHub를 확인하고, 새 버전이 나오면 메뉴 막대 아이콘에 점을 표시합니다. **Download**를 클릭한 뒤 응용 프로그램 폴더의 앱을 교체하세요. 설정과 레이아웃은 유지됩니다. 모든 변경 사항은 [변경 기록](../../CHANGELOG.md)에 있습니다.

**큰 모니터나 울트라와이드에서 마우스 포인터를 찾으려면?**  
Ctrl을 두 번 누르세요. Mouse Utilities가 화면을 어둡게 하고 포인터 주위에 밝은 원을 보여 줍니다. 마우스를 흔들거나 Ctrl + Option + Shift + F(PC 키보드: Ctrl + Alt + Shift + F)를 눌러도 됩니다.

**Mac에서 화면 녹화나 프레젠테이션 중에 마우스 클릭을 강조하려면?**  
Ctrl + Option + Shift + H나 메뉴에서 클릭 강조를 켜세요. 클릭할 때마다 색 링이 나타납니다(왼쪽은 노란색, 오른쪽은 분홍색).

**앱이 단축키를 Windows 키 이름으로 보여 줄 수 있나요?**  
네. *Settings → General → Show keys as*에서 Windows 이름(Ctrl, Alt, Win), Mac 이름(Ctrl, Option, Cmd), Mac 기호(⌃ ⌥ ⌘) 중에서 고르세요.

**Mac에서 창을 항상 위에 두려면?**  
창을 클릭하고 Ctrl + Option + T(PC 키보드: Ctrl + Alt + T)를 누르세요. Always On Top은 무언가가 창을 가리면 다시 다른 창 위로 올리고 색 테두리로 표시합니다. 같은 단축키로 해제합니다.

**macOS에서 아무 창이나 PIP로 볼 수 있나요?**  
네. 창에서 Ctrl + Option + Shift + T를 누르면 라이브 미리 보기가 전체 화면 앱을 포함한 모든 것 위에 떠 있습니다. 보기 전용이며, 이중 클릭하면 원래 창으로 이동합니다. 화면 기록 권한이 필요합니다.

**Mac에서 여러 파일의 이름을 한 번에 바꾸려면?**  
Finder에서 파일을 선택하고 Ctrl + Option + R(PC 키보드: Ctrl + Alt + R)을 누르세요. PowerRename이 그 파일들로 열리면 찾을 내용과 바꿀 내용을 입력하고, 미리 보기를 확인한 뒤 **Rename**을 클릭합니다. **Undo**로 이전 이름을 되돌릴 수 있습니다.

**정규 표현식과 번호 매기기를 지원하는 macOS용 PowerRename이 있나요?**  
네. Tessellarium의 PowerRename은 그룹($1, $2)이 있는 정규 표현식, 시작 값·간격·자릿수를 고르는 `{n}` 번호 매기기, 대소문자 변환, 이름만 또는 확장자만 바꾸기를 지원하며, 충돌을 건너뛰는 실시간 미리 보기를 제공합니다.

**Mac에서 단축키 하나로 앱 묶음을 열려면?**  
창을 배치한 뒤 Tessellarium 메뉴에서 **Save current windows as a workspace**를 클릭하세요. Ctrl + Option + Shift + 1(PC 키보드: Ctrl + Alt + Shift + 1)을 누르면 첫 번째 작업 공간이 열리고, 없는 앱이 실행되며 모든 창이 제 영역으로 돌아갑니다.

**macOS용 PowerToys Workspaces가 있나요?**  
네. Tessellarium의 Workspaces 모듈은 앱을 모니터, 영역과 함께 저장하고 단축키 하나로 복원합니다(최대 아홉 개). Zones 레이아웃과 함께 작동하며 모니터가 부족해도 알맞게 배치합니다.

---

## 라이선스

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium는 독립 프로젝트입니다. Microsoft PowerToys FancyZones 같은 존 기반 창 관리자에서 영감을 받았지만 Microsoft와 제휴하거나 Microsoft의 승인 또는 후원을 받지 않았습니다. PowerToys와 FancyZones는 Microsoft Corporation의 상표입니다. macOS는 Apple Inc.의 상표입니다.*
