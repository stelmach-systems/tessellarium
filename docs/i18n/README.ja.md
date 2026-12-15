<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: PowerToys スタイルの macOS 向け無料ツール。Zones、Keyboard Manager、Mouse Utilities、Always On Top、PowerRename" width="100%">

# Tessellarium

**PowerToys スタイルの macOS 向け無料ツール: 大型・ウルトラワイドモニター用のウインドウゾーン、Mac で使える Windows ショートカット、マウス補助、常に最前面のウインドウ、ファイルの一括リネーム。**

無料・オープンソース · ネイティブ Swift · メニューバーアプリ · トラッキングなし

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · **日本語** · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[すべての人へ](#すべての人へ) · [開発者向け](#開発者向け) · [FAQ](#faq)

**1.4.0 の新機能:** ✏️ PowerRename: 検索と置換、正規表現、連番、ライブプレビューで多数のファイルを一度にリネームできます。Finder でファイルを選び、Ctrl + Option + R を押します。 [リリースノート](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.4.0) · [変更履歴](../../CHANGELOG.md)

</div>

---

## すべての人へ

### Tessellarium とは?

Tessellarium は、**PowerToys スタイルのツールを Mac にもたらす**無料・オープンソースのメニューバーアプリです。小さな用事ごとに別のアプリを入れる代わりに、複数のツール(モジュール)を持つ 1 つのアプリから必要なものだけをオンにできます。ウインドウをゾーンに並べる、Windows のショートカットを使う、マウスポインタを見つける、ウインドウを最前面に保つ、多数のファイルを一度にリネームする、といったことができます。

<img src="../../docs/assets/suite.svg" alt="Tessellarium のモジュール: Zones、Keyboard Manager、Mouse Utilities、Always On Top、PowerRename。次は Workspaces" width="100%">

| | モジュール | 内容 | 試してみる |
|---|---|---|---|
| 🪟 | **[Zones](#zones)** | どんなモニター(特にウルトラワイド)も自分のゾーンに分割し、ウインドウを配置します。 | **Shift** を押しながらウインドウをドラッグ |
| ⌨️ | **[Keyboard Manager](#keyboard-manager)** | キーとショートカットを割り当て直します。**Windows → Mac** テンプレートで Ctrl+C、Ctrl+V、Alt+Tab、Home/End が PC と同じように動きます。 | *Settings → Keyboard Manager → Add* |
| 🖱️ | **[Mouse Utilities](#mouse-utilities)** | 大画面でポインタを見つけ、クリックをハイライトし、十字線を表示します。 | **Ctrl** を 2 回押す |
| 📌 | **[Always On Top](#always-on-top)** | ウインドウを他より前面に保つか、ピクチャ・イン・ピクチャのライブプレビューを浮かべます。 | ウインドウをクリックして **Ctrl + Option + T** |
| ✏️ | **[PowerRename](#powerrename)** | 多数のファイルを一度にリネーム: 検索と置換、正規表現、連番、大文字・小文字の変換。ライブプレビューと取り消し付き。 | Finder でファイルを選び **Ctrl + Option + R** |
| 🔜 | *近日公開* | **Workspaces**(アプリのセットをそれぞれの位置で開く)。 | — |

### 1 つのアプリに多くのツール

- 🧰 **ツールを選べる。** 各モジュールは設定でオン・オフでき、すべてメニューバーの 1 つのアイコンにまとまっています。
- 🔒 **プライバシー重視。** 何も収集せず、アカウントも不要で、設定はローカルのファイル 1 つに保存します。
- 🌍 **英語とポーランド語のインターフェイス**。macOS の言語に合わせて切り替わります(設定で変更可能)。
- 🔔 **アップデート通知**。1 日 1 回 GitHub Releases を確認し、新しいバージョンが出ると macOS の通知とメニュー内のバナーでお知らせします。自動でインストールされることはなく、設定でオフにできます。

### インストール

> 動作環境: macOS 14 Sonoma 以降(Apple シリコンまたは Intel)。

[Releases](https://github.com/stelmach-systems/tessellarium/releases) から最新の `Tessellarium-x.y.z.zip` をダウンロードして展開し、**Tessellarium.app** をアプリケーションフォルダにドラッグします。署名済みですが Apple の公証は受けていないため、初回は右クリックして **開く** を選んでください(または システム設定 → プライバシーとセキュリティ → **このまま開く**)。自分でビルドする場合は 2 分です:

```bash
xcode-select --install
git clone https://github.com/stelmach-systems/tessellarium.git
cd tessellarium
scripts/build-app.sh --install --run
```

初回起動時に **アクセシビリティ** を許可してください: *システム設定 → プライバシーとセキュリティ → アクセシビリティ → Tessellarium*。他のアプリのウインドウを動かすアプリには macOS がこれを要求します。

### Zones

macOS はウインドウを画面の左半分か右半分に置くことができます。しかし大型モニタやウルトラワイドではそれでは足りません。中央に広いエリア、両側に細いエリアなど、3〜5 個の領域が欲しくなります。Tessellarium なら、その領域(**ゾーン**)を一度描くだけで、あとはウインドウを瞬時に配置できます。

<img src="../../docs/assets/how-it-works.svg" alt="Shift を押しながらウインドウをドラッグするとガラス風のゾーンが表示され、ハイライトされたゾーンにスナップします" width="100%">

- 🪟 **ドラッグでスナップ。** **⇧ Shift** を押しながらタイトルバーでウインドウをドラッグ。ゾーンが表示され、離した位置のゾーンにウインドウが収まります。
- 🧩 **複数ゾーンにまたがる。** さらに **⌘ Command** を押して複数ゾーンをなぞるか、2 つのゾーンの隙間にドロップします。
- ⌨️ **キーボードで操作。** マウスに触れずにウインドウの移動・拡張・最大化ができます。
- 🎨 **自由なレイアウト。** 列、行、グリッド、広いフォーカスエリア、完全に自由なキャンバス。ゾーンの移動とサイズ変更ができ、端同士が吸着します。
- 🖥️ **モニタごとに別レイアウト。** ウルトラワイドは 3 列、ノートの画面は 2 分割。メニューバーからワンクリックで切り替え。

<img src="../../docs/assets/layouts.svg" alt="内蔵テンプレート: 中央フォーカス、3 列、中央+分割サイド、4 列、グリッド" width="100%">

### Keyboard Manager

Keyboard Manager は、すべてのアプリまたは選んだアプリだけで、キーやショートカットの動作を変えます。毎日 Windows と Mac を行き来する人や、Mac で PC 用キーボードを使う人のための機能です。

**3 ステップで開始**

1. *Settings → Keyboard Manager* を開き、テンプレート(たとえば **Windows → Mac**)の横の **Add** をクリックします。
2. **入力監視** を許可します: *システム設定 → プライバシーとセキュリティ → 入力監視 → Tessellarium*。アクセスが許可されるとモジュールが自動で再試行します。
3. 完了です。Ctrl+C でコピー、Home で行頭へ、Alt+Tab でアプリ切り替えができます。

| テンプレート | 内容 |
|---|---|
| **Windows → Mac** | **Ctrl + 任意の文字・数字・記号** が Shift の有無にかかわらず ⌘ Cmd として動作: Ctrl+C/V/X/Z、Ctrl+A/S/F、Ctrl+R 再読み込み、Ctrl+L アドレスバー、Ctrl+T/W タブ、Ctrl+Shift+T タブを再度開く、Ctrl+Shift+N プライベートウインドウなど。例外は Ctrl+H と Ctrl+Q です(⌘H はアプリを隠し、⌘Q は終了するため)。Ctrl+Y でやり直し。Ctrl + Option のショートカット(Zones など)はそのままです。Home/End と Ctrl+Home/End は PC と同じ、Ctrl+←/→ で単語移動、Ctrl+Backspace で単語削除、Alt+Tab でアプリ切り替え、Alt+F4 でウインドウを閉じる、Win キー単独で Spotlight、Print Screen と Win+Shift+S でスクリーンショット。ターミナルと仮想マシンでは Mac の配列のままです。以前に追加したセットにも新しい Ctrl ルールが自動で加わります。 |
| **Swap ⌃ and ⌘** | Control と Command をクリック時も含めてどこでも入れ替えます。Ctrl を PC のように使う一番簡単な方法です。 |
| **PC keyboard on a Mac** | 左の Alt と Win を入れ替え、Mac のキーボードと同じく ⌘ がスペースバーの隣に来ます。右 Alt(AltGr)はそのままなので、特殊文字はこれまでどおり入力できます。 |
| **Developer: text navigation** | PC 風のテキスト移動だけ: Home/End、Ctrl+Home/End、Ctrl+矢印、Ctrl+Backspace。⌘ のショートカットは Mac のままです。 |

- **独自の割り当て。** **Custom remap** をクリックし、押すキーまたはショートカットと、代わりに送るものを記録します。キーを無効にすることもできます。修飾キーを単独で押したときの動作(⌘ 単独で Spotlight)や、キーボードの片側だけで修飾キーを入れ替える設定もできます。
- **アプリごとの例外。** 各ルールセットに *Off in* と *Only in* のアプリリストがあります。リストの上にあるセットが優先されます。
- **知っておくと良いこと。** パスワード欄では macOS がセキュア入力を有効にし、すべてのアプリからキーボードを隠すため、割り当ては一時停止します。Caps Lock、fn/🌐、Touch ID は割り当て直せません。ルールは物理的に押したキーに対して適用されます。

### Mouse Utilities

大きなモニターや複数モニター、プレゼン、画面収録のための 3 つの小さな機能です。*Settings → Mouse Utilities* でオンにして調整できます。クリックのハイライトと十字線はメニューバーのメニューにもスイッチがあります。

| ツール | 内容 | 使い方 |
|---|---|---|
| 🔦 **Find my mouse** | 画面を暗くし、ポインタの周りに明るい円を残します。クリック、キー入力、または 3 秒間動かさないと消えます。円の大きさと暗さは調整できます。 | **Ctrl** を 2 回押す、マウスを振る、または **Ctrl + Option + Shift + F**(PC キーボード: Ctrl + Alt + Shift + F)。設定で選びます。 |
| 🟡 **Click highlighter** | クリックごとに色付きのリング: 左ボタンは黄色、右ボタンはピンク。色と大きさは調整できます。 | **Ctrl + Option + Shift + H**(PC キーボード: Ctrl + Alt + Shift + H)でオン・オフ。 |
| ➕ **Crosshairs** | すべての画面を横切り、ポインタで交わる線。色、太さ、不透明度、ポインタ周りの隙間を調整できます。 | **Ctrl + Option + Shift + P**(PC キーボード: Ctrl + Alt + Shift + P)でオン・オフ。 |

Find my mouse は最初から有効です(Ctrl を 2 回)。ハイライトと十字線は最初はオフです。エフェクトはクリックを通し、表示中だけ存在し、アクセシビリティ以外の権限は不要です。

### Always On Top

ほかのウインドウで作業している間も、ビデオ通話、チャット、メモ、ビルドログ、動画などのウインドウを見える状態に保ちます。macOS には他のアプリのウインドウを固定する公開された方法がないため、Tessellarium には 2 つのモードがあります。

| モード | 内容 | ショートカット |
|---|---|---|
| 📌 **On top** | 実際のウインドウはそのまま操作できます。他のウインドウが前面に来るたびに、Tessellarium が固定したウインドウを再び最前面に戻します(一瞬だけ隠れることがあります)。色付きの枠で示されます。 | ウインドウをクリックして **Ctrl + Option + T**(PC キーボード: Ctrl + Alt + T)。同じショートカットで解除します。 |
| 🖼️ **Live preview** | ウインドウの表示専用ライブコピー(ピクチャ・イン・ピクチャ)を、フルスクリーンアプリも含むすべての上に浮かべます。右上に表示され、ドラッグで移動、縦横比を保ってサイズ変更、ポインタを乗せると閉じるボタン、ダブルクリックで元のウインドウへ移動します。 | ウインドウをクリックして **Ctrl + Option + Shift + T**(PC キーボード: Ctrl + Alt + Shift + T)。 |

- 複数のウインドウを固定できます。メニューバーのメニューに解除ボタン付きで一覧表示され、閉じたウインドウは自動で消えます。固定中のウインドウでもう一方のショートカットを押すとモードが切り替わります。
- マウスボタンを押している間は前面に戻さないので、ドラッグや選択が途切れることはありません。
- *Settings → Always On Top*: 枠のオン・オフ、色(既定は紫)と太さ、プレビューの不透明度、ショートカットのオン・オフ。
- **Live preview** には **画面収録** の権限が必要で、初回使用時に求められます: *システム設定 → プライバシーとセキュリティ → 画面収録とシステムオーディオ録音 → Tessellarium*。**On top** はアクセシビリティだけで動きます。

### PowerRename

旅行の写真、請求書、書き出したファイルなど、数十から数百のファイルを一度にリネームし、何かが変わる前にすべての新しい名前を確認できます。

**始め方は 3 通り**

1. Finder でファイルを選び **Ctrl + Option + R**(PC キーボード: Ctrl + Alt + R)を押します。初回は、Tessellarium が Finder を制御してよいか macOS が確認します(読み取るのは選択中のファイルだけです)。
2. Finder で右クリック → **サービス**(または **クイックアクション**)→ **Rename with Tessellarium**。
3. Tessellarium のメニュー → **Rename files…** を選び、ファイルをウインドウにドラッグするか **Add files…** をクリックします。

| オプション | 内容 |
|---|---|
| **Search for / Replace with** | 既定ではただのテキストです。**Regular expressions** をオンにするとパターンとグループ(`$1`、`$2`)が使えます。**Match case** と **All occurrences** はスイッチです。 |
| **{n}** | *Replace with* に `{n}` を入れると(例: `写真 {n}`)ファイルに連番が付きます。開始値、増分、桁数(001、002…)を選べます。 |
| **Apply to** | Name only、Extension only、Name and extension のいずれか。 |
| **Case** | Unchanged、lowercase、UPPERCASE、Title Case、Sentence case のいずれか。 |
| **Files / Folders** | ファイル、フォルダ、またはその両方をリネームするかを選びます。 |

- **ライブプレビュー。** 各行に現在の名前と新しい名前が表示されます。重複する名前や macOS が受け付けない名前は印が付いてスキップされるので、何かが上書きされることはありません。
- **安全なリネームと取り消し。** 各ファイルはいったん一時的な名前になってから最終的な名前になるので、入れ替え(a → b、b → a)や大文字・小文字だけの変更(photo.JPG → photo.jpg)もできます。**Undo** で直前のリネームを元に戻せます。

### アップデート

Tessellarium は 1 日に 1 回、匿名で GitHub Releases に新しいバージョンがあるか問い合わせます。新しいバージョンがあると、メニューバーのアイコンに点が付き、メニューに変更内容と **Download**、**Skip this version** が表示され、バージョンごとに macOS の通知が 1 回届きます。自動でダウンロードやインストールされることはありません。**Download** でリリースページが開くので、アプリケーションフォルダのアプリを置き換えてください。設定とレイアウトはそのまま残ります。毎日のチェックや通知のオフ、手動の **Check now** は *Settings → General → Updates* から行えます。

### キーボードショートカット

記号は Mac のキー名です。意味と、Windows(PC)キーボードでの対応キーは次のとおりです:

| 記号 | Mac のキー | PC キーボード |
|---|---|---|
| ⌘ | Command | Win ⊞ |
| ⌥ | Option | Alt |
| ⌃ | Control | Ctrl |
| ⇧ | Shift | Shift |
| ↩ | Return | Enter |

*PC keyboard on a Mac* テンプレートを使うと左の Alt と Win が入れ替わり、スペースバー隣のキーが ⌘ になります。

アプリ内ではショートカットの表記を選べます: *Settings → General → Show keys as* → **Mac の名前**(Ctrl + Option + Shift + H、既定)、**Windows の名前**(Ctrl + Alt + Shift + H)、**Mac の記号**(⌃⌥⇧H)。

| ショートカット | 動作 |
|---|---|
| ⇧ Shift + ドラッグ | ゾーンを表示してウインドウをスナップ |
| ⇧ ⌘ + ドラッグ<br><sub>Shift + Command + ドラッグ · PC: Shift + Win + ドラッグ</sub> | 複数ゾーンにまたがる |
| ⌃ ⌥ ← / →<br><sub>Control + Option + ← / → · PC: Ctrl + Alt + ← / →</sub> | 前 / 次のゾーンへ移動(最後のゾーンの次は隣のモニタへ) |
| ⌃ ⌥ ⇧ ← / →<br><sub>Control + Option + Shift + ← / → · PC: Ctrl + Alt + Shift + ← / →</sub> | 隣のゾーンまでウインドウを広げる |
| ⌃ ⌥ 1 … 9<br><sub>Control + Option + 1 … 9 · PC: Ctrl + Alt + 1 … 9</sub> | ゾーン 1〜9 に配置 |
| ⌃ ⌥ ↩<br><sub>Control + Option + Return · PC: Ctrl + Alt + Enter</sub> | 画面全体に広げる |
| ⌃ ⌥ E<br><sub>Control + Option + E · PC: Ctrl + Alt + E</sub> | レイアウトエディタを開く |
| ⌃ ⌥ ⇧ F<br><sub>Control + Option + Shift + F · PC: Ctrl + Alt + Shift + F</sub> | マウスを探す(Mouse Utilities) |
| ⌃ ⌥ ⇧ H<br><sub>Control + Option + Shift + H · PC: Ctrl + Alt + Shift + H</sub> | クリックのハイライトをオン / オフ |
| ⌃ ⌥ ⇧ P<br><sub>Control + Option + Shift + P · PC: Ctrl + Alt + Shift + P</sub> | 十字線をオン / オフ |
| ⌃ ⌥ T<br><sub>Control + Option + T · PC: Ctrl + Alt + T</sub> | クリックしたウインドウを最前面に固定 / 解除(Always On Top) |
| ⌃ ⌥ ⇧ T<br><sub>Control + Option + Shift + T · PC: Ctrl + Alt + Shift + T</sub> | ウインドウのライブプレビューをすべての上に表示 |
| ⌃ ⌥ R<br><sub>Control + Option + R · PC: Ctrl + Alt + R</sub> | Finder で選択したファイルをリネーム(PowerRename) |

ドラッグ用のキーは *設定 → Zones* で変更できます。

---

## 開発者向け

### アーキテクチャ

<img src="../../docs/assets/modules.svg" alt="アーキテクチャ: メニューバーアプリ、共有サービスを持つモジュールレジストリ、Zones・Keyboard Manager・Mouse Utilities・Always On Top・PowerRename モジュールと今後のモジュール" width="100%">

Tessellarium は **Swift 5.9、SwiftUI と AppKit** で書かれたネイティブのメニューバーアプリで、Swift Package としてビルドされます。ツール群として設計されており、各ツールは共通コア(設定、権限、ショートカット、UI キット)に接続する **モジュール** です。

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
└── Modules/Rename/ RenameEngine (pure), two-phase mover, Finder selection,
                    rename window, Finder Service
```

**Keyboard Manager の仕組み**

HID レベルのアクティブな `CGEventTap` が専用スレッドで動くため、メインスレッドが混んでいても入力が遅くなりません。各キーイベントは `RemapCore` を通ります。これはユニットテスト付きの純粋なステートマシンです。ルールは物理的に押されたキーに一致し、割り当て直したキーは `CGEvent(keyboardEventSource:)` で作り直されるので文字も新しいキーに合います。修飾キーの入れ替えは、どのルールにも使われなかったイベントだけを書き換えます。ルールは最前面のアプリごとにコンパイルされるため、アプリごとの例外は入力時に負荷になりません。パスワード欄では macOS がセキュア入力を有効にしてすべての tap からキーを隠すため、そこでは割り当てが停止します。

**Mouse Utilities の仕組み**

`NSEvent` モニタは、ツールが必要とするときだけマウスと修飾キーを監視します。ユニットテスト付きの純粋なロジック `MouseLogic` が Ctrl の 2 回押しとマウスの振りを検出し、十字線の線を計算します。各エフェクトは画面ごとの枠なしでクリックを通す `NSPanel`(`ignoresMouseEvents`)で、表示中だけ存在するため、待機中は何も描画しません。

**Always On Top の仕組み**

macOS には他のアプリのウインドウレベルを変える公開 API がありません。そこで **On top** は、別のアプリがアクティブになったり別のウインドウが前面に来たりするたびに `AXRaise` で実際のウインドウを再び前面に出し、さらに 1 秒ごとに安全確認を行い、マウスボタンが押されている間は停止します。枠はウインドウのすぐ上に置かれたクリックを通す `NSPanel` です。**Live preview** はその 1 つのウインドウを ScreenCaptureKit(`SCStream`、30 fps)で、フルスクリーンを含むすべての操作スペースに表示される枠なしのフローティングパネルへ送ります。固定は `CGWindowID` で識別するため、閉じたウインドウは自動で外れます。

**PowerRename の仕組み**

ユニットテスト済みの純粋なロジック `RenameEngine` が、新しい名前をそれぞれ計算し(検索と置換または `NSRegularExpression`、`{n}` カウンタ、大文字・小文字、名前と拡張子の分離)、フォルダごとに重複を確認します。適用は 2 段階です。各項目はまず隠れた一時的な名前に、次に最終的な名前に変わり、深いパスから順に処理するので、フォルダをリネームしても中のパスが壊れません。失敗すると元の名前に戻します。Finder の選択は小さな Apple Event(オートメーション権限)で取得し、サービスは `Info.plist`(`NSServices`)で宣言しています。

**Zones の仕組み**

1. リッスン専用の `CGEventTap` が左ボタンのドラッグを監視します。最初のイベントでカーソル下のウインドウを特定し(`AXUIElementCopyElementAtPosition`)、リサイズやテキスト選択ではなく本当に移動しているかを確認します。
2. 修飾キーを押している間、カーソル位置をキャッシュ済みのゾーン矩形と照合し、クリックを透過する `NSPanel` が `NSVisualEffectView` のぼかしでゾーンを描画します。
3. ボタンを離すと `AXUIElementSetAttributeValue` でウインドウのサイズと位置を設定します(サイズ → 位置 → サイズの順で、モニタ間の移動にも対応)。
4. ゾーンは画面の使用可能領域に対する比率(0〜1)で保存されるため、1 つのレイアウトがどの解像度にも合います。レイアウトはディスプレイ UUID ごとに割り当てられます。

**モジュールの追加**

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

### ビルド・テスト・ベンチマーク

```bash
swift build
swift test
scripts/build-app.sh release
./build/Tessellarium.app/Contents/MacOS/Tessellarium --bench
scripts/make-release.sh 0.2.0   # bump version, build, zip, GitHub Release
```

`build-app.sh` は安定したローカル署名 ID があればそれで署名するため、再ビルドしてもアクセシビリティ権限が保たれます。なければアドホック署名になります。`SIGN_IDENTITY` で指定できます。`--bench` はドラッグ処理を 6 000 回実行して JSON を出力します。

### パフォーマンス(Apple シリコン、release ビルド)

| 指標 | 結果 |
|---|---|
| アイドル時の CPU | 0 %(権限付与後はポーリングなし) |
| アイドル時のメモリ | 約 30 MB |
| ドラッグイベントごとのゾーン判定 | 約 0.2 µs(120 Hz の 1 フレームは 8 300 µs) |
| 1 イベントの処理全体 | 0.003〜0.03 ms |
| ハイライト変更時のオーバーレイ再描画 | 約 1 ms |
| アプリコードのリーク(`leaks --atExit`) | 0 |
| テスト | ユニットテストとパフォーマンステスト 105 件 |

### プライバシーとセキュリティ

- 解析やテレメトリはありません。ネットワーク通信は、新しいバージョンを確認するための 1 日 1 回の匿名リクエスト(GitHub Releases)だけで、設定でオフにできます。
- 設定ファイル: `~/Library/Application Support/Tessellarium/settings.json`。
- アクセシビリティはウインドウの位置とサイズの読み書きにのみ使用します。
- Keyboard Manager はキー入力を見るために **入力監視** を必要とします。キーはその場で書き換えるだけで、入力内容を保存・記録・送信することはありません。
- Mouse Utilities に追加の権限は不要です。エフェクトはクリックを通し、あなたの画面にだけ表示され、何も記録しません。
- Always On Top: ライブプレビューは、選んだ 1 つのウインドウをあなたの画面に表示するためだけに画面収録を使います。保存も送信もしません。**On top** モードはアクセシビリティだけで動きます。
- PowerRename はあなたが追加したファイルだけをリネームし、事前にすべての新しい名前を表示します。Finder の選択を読み取るため、Finder に対する **オートメーション** 権限を一度だけ求めます(*システム設定 → プライバシーとセキュリティ → オートメーション*)。

### コントリビュート

Issue とプルリクエストを歓迎します。プルリクエストの前に `swift test` を実行してください。

---

## FAQ

**Mac でウインドウをカスタムゾーンにスナップするには?**  
Tessellarium をインストールしてアクセシビリティを許可し、⇧ Shift を押しながらウインドウをドラッグします。レイアウトはエディタ(⌃⌥E = Control+Option+E)で選択・作成できます。

**macOS 用の FancyZones の代わりはありますか?**  
はい。Tessellarium は同じ発想、つまりドラッグでのスナップと複数ゾーン対応のカスタムゾーンレイアウトを、ネイティブで無料のオープンソース Mac アプリとして提供します。

**49 インチのウルトラワイドモニタを 3 つ以上の領域に分けるには?**  
*中央フォーカス* か *3 / 4 列* のテンプレートを選ぶか、自分でレイアウトを描き、メニューバーからそのモニタに割り当てます。

**Rectangle、Magnet、Moom、Loop との違いは?**  
いずれも優れたツールで、主に半分や 3 分の 1 といった既定の位置を中心に作られています。Tessellarium はモニタごとの自分専用のゾーンレイアウト、ビジュアルエディタ、ドラッグ&ドロップでのスナップを中心に作られており、大画面やウルトラワイドで最も役立ちます。

**複数のモニタで使えますか?**  
はい。ディスプレイごとにレイアウトを持ち、⌃⌥←/→ (Control+Option+←/→) で最後のゾーンの次は隣のモニタへ移動します。

**データを収集しますか?**  
いいえ。送信するのは最新バージョン番号を GitHub に尋ねる 1 日 1 回の匿名リクエストだけで、オフにもできます。

**Mac で Windows のキーボードショートカットを使うには?**  
Keyboard Manager で *Windows → Mac* テンプレートを追加します。Ctrl+C/V/X/Z、Home/End、Ctrl+矢印、Alt+Tab、Alt+F4 が Windows と同じように動き、ターミナルと仮想マシンは Mac の配列のままです。

**Karabiner-Elements のもっと簡単な無料の代替はありますか?**  
日常的なキーの割り当てなら、あります。Keyboard Manager は、設定ファイルもシステムドライバも使わずに、普通の設定画面でテンプレート、独自の割り当ての記録、アプリごとの例外を扱えます。非常に複雑なルールには引き続き Karabiner-Elements が適しています。

**Mac で PC 用キーボードを使えますか?**  
はい。*PC keyboard on a Mac* テンプレートが左の Alt と Win を入れ替えて ⌘ をスペースバーの隣にし、右 Alt(AltGr)は特殊文字の入力にそのまま使えます。

**Keyboard Manager は入力内容を記録しますか?**  
いいえ。キーイベントをその場で書き換えるだけで、保存も送信もしません。キーを割り当て直すアプリはすべてキー入力を見る必要があるため、macOS が入力監視の許可を求めます。

**Tessellarium をアップデートするには?**  
アプリが 1 日 1 回 GitHub を確認し、新しいバージョンがあるとメニューバーのアイコンに点を表示します。**Download** をクリックし、アプリケーションフォルダのアプリを置き換えてください。設定とレイアウトは残ります。すべての変更は [変更履歴](../../CHANGELOG.md) にあります。

**大きなモニターやウルトラワイドでマウスポインタを見つけるには?**  
Ctrl を 2 回押します。Mouse Utilities が画面を暗くし、ポインタの周りに明るい円を表示します。マウスを振るか、Ctrl + Option + Shift + F(PC キーボード: Ctrl + Alt + Shift + F)でも使えます。

**Mac で画面収録やプレゼンのときにマウスクリックをハイライトするには?**  
Ctrl + Option + Shift + H またはメニューからクリックのハイライトをオンにします。クリックごとに色付きのリングが表示されます(左は黄色、右はピンク)。

**ショートカットを Windows のキー名で表示できますか?**  
はい。*Settings → General → Show keys as* で Windows の名前(Ctrl、Alt、Win)、Mac の名前(Ctrl、Option、Cmd)、Mac の記号(⌃ ⌥ ⌘)から選べます。

**Mac でウインドウを常に最前面に表示するには?**  
ウインドウをクリックして Ctrl + Option + T(PC キーボード: Ctrl + Alt + T)を押します。Always On Top は何かに隠れるたびにウインドウを他より前面に戻し、色付きの枠で示します。同じショートカットで解除します。

**macOS で任意のウインドウをピクチャ・イン・ピクチャにできますか?**  
はい。ウインドウ上で Ctrl + Option + Shift + T を押すと、フルスクリーンアプリも含むすべての上にライブプレビューが浮かびます。表示専用で、ダブルクリックすると元のウインドウに移動します。画面収録の権限が必要です。

**Mac で複数のファイルを一度にリネームするには?**  
Finder でファイルを選び、Ctrl + Option + R(PC キーボード: Ctrl + Alt + R)を押します。PowerRename がそのファイルで開くので、検索する文字と置換後の文字を入力し、プレビューを確認して **Rename** をクリックします。**Undo** で元の名前に戻せます。

**正規表現と連番が使える macOS 版 PowerRename はありますか?**  
はい。Tessellarium の PowerRename は、グループ($1、$2)付きの正規表現、開始値・増分・桁数を選べる `{n}` 連番、大文字・小文字の変換、名前だけ・拡張子だけのリネームに対応し、重複をスキップするライブプレビューがあります。

---

## ライセンス

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium は独立したプロジェクトです。Microsoft PowerToys FancyZones などのゾーン型ウインドウマネージャに着想を得ていますが、Microsoft とは提携しておらず、Microsoft による承認や後援も受けていません。PowerToys と FancyZones は Microsoft Corporation の商標です。macOS は Apple Inc. の商標です。*
