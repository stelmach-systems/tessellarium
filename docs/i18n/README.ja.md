<div align="center">

<img src="../../docs/assets/banner.svg" alt="Tessellarium: macOS 用のカスタムウインドウゾーン" width="100%">

# Tessellarium

**macOS 用のカスタムウインドウゾーン。どんなモニタでも、特に 49 インチのウルトラワイドを自分のレイアウトに分割し、ドラッグひとつ・ショートカットひとつでウインドウをはめ込めます。**

無料・オープンソース · ネイティブ Swift · メニューバーアプリ · トラッキングなし

[English](../../README.md) · [Polski](README.pl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Français](README.fr.md) · [Português](README.pt-BR.md) · [Українська](README.uk.md) · **日本語** · [简体中文](README.zh-CN.md) · [한국어](README.ko.md)

[すべての人へ](#すべての人へ) · [開発者向け](#開発者向け) · [FAQ](#faq)

**1.1.0 の新機能:** ⌨️ Keyboard Manager — キーとショートカットのリマップ。すぐ使える **Windows → Mac** テンプレート付き。[リリースノート](https://github.com/stelmach-systems/tessellarium/releases/tag/v1.1.0) · [変更履歴](../../CHANGELOG.md)

</div>

---

## すべての人へ

### Tessellarium とは?

macOS はウインドウを画面の左半分か右半分に置くことができます。しかし大型モニタやウルトラワイドではそれでは足りません。中央に広いエリア、両側に細いエリアなど、3〜5 個の領域が欲しくなります。Tessellarium なら、その領域(**ゾーン**)を一度描くだけで、あとはウインドウを瞬時に配置できます。

<img src="../../docs/assets/how-it-works.svg" alt="Shift を押しながらウインドウをドラッグするとガラス風のゾーンが表示され、ハイライトされたゾーンにスナップします" width="100%">

### できること

- 🪟 **ドラッグでスナップ。** **⇧ Shift** を押しながらタイトルバーでウインドウをドラッグ。ゾーンが表示され、離した位置のゾーンにウインドウが収まります。
- 🧩 **複数ゾーンにまたがる。** さらに **⌘ Command** を押して複数ゾーンをなぞるか、2 つのゾーンの隙間にドロップします。
- ⌨️ **キーボードで操作。** マウスに触れずにウインドウの移動・拡張・最大化ができます。
- 🎨 **自由なレイアウト。** 列、行、グリッド、広いフォーカスエリア、完全に自由なキャンバス。ゾーンの移動とサイズ変更ができ、端同士が吸着します。
- 🖥️ **モニタごとに別レイアウト。** ウルトラワイドは 3 列、ノートの画面は 2 分割。メニューバーからワンクリックで切り替え。
- ⌨️ **Keyboard Manager。** 任意のキーやショートカットを、全体またはアプリごとに割り当て直せます。テンプレート: **Windows → Mac**(Ctrl+C/V/X/Z、Home/End、Ctrl+矢印、Alt+Tab、Alt+F4、Win キーで Spotlight)、Ctrl ↔ ⌘ の入れ替え、Mac で PC キーボード、開発者向けテキスト移動。ターミナルと仮想マシンでは Mac の配列のままです。
- 🔒 **プライバシー重視。** 何も収集せず、アカウントも不要で、設定はローカルのファイル 1 つに保存します。
- 🌍 **英語とポーランド語のインターフェイス**。macOS の言語に合わせて切り替わります(設定で変更可能)。
- 🔔 **アップデート通知**。1 日 1 回 GitHub Releases を確認し、新しいバージョンが出ると macOS の通知とメニュー内のバナーでお知らせします。自動でインストールされることはなく、設定でオフにできます。

<img src="../../docs/assets/layouts.svg" alt="内蔵テンプレート: 中央フォーカス、3 列、中央+分割サイド、4 列、グリッド" width="100%">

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

### キーボードショートカット

| ショートカット | 動作 |
|---|---|
| ⇧ + ドラッグ | ゾーンを表示してウインドウをスナップ |
| ⇧ ⌘ + ドラッグ | 複数ゾーンにまたがる |
| ⌃ ⌥ ← / → | 前 / 次のゾーンへ移動(最後のゾーンの次は隣のモニタへ) |
| ⌃ ⌥ ⇧ ← / → | 隣のゾーンまでウインドウを広げる |
| ⌃ ⌥ 1 … 9 | ゾーン 1〜9 に配置 |
| ⌃ ⌥ ↩ | 画面全体に広げる |
| ⌃ ⌥ E | レイアウトエディタを開く |

ドラッグ用のキーは *設定 → Zones* で変更できます。

---

## 開発者向け

### アーキテクチャ

<img src="../../docs/assets/modules.svg" alt="アーキテクチャ: メニューバーアプリ、共有サービスを持つモジュールレジストリ、Zones モジュールと今後のモジュール" width="100%">

Tessellarium は **Swift 5.9、SwiftUI と AppKit** で書かれたネイティブのメニューバーアプリで、Swift Package としてビルドされます。ツール群として設計されており、各ツールは共通コア(設定、権限、ショートカット、UI キット)に接続する **モジュール** です。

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
| テスト | ユニットテストとパフォーマンステスト 71 件 |

### プライバシーとセキュリティ

- 解析やテレメトリはありません。ネットワーク通信は、新しいバージョンを確認するための 1 日 1 回の匿名リクエスト(GitHub Releases)だけで、設定でオフにできます。
- 設定ファイル: `~/Library/Application Support/Tessellarium/settings.json`。
- アクセシビリティはウインドウの位置とサイズの読み書きにのみ使用します。

### コントリビュート

Issue とプルリクエストを歓迎します。プルリクエストの前に `swift test` を実行してください。

---

## FAQ

**Mac でウインドウをカスタムゾーンにスナップするには?**  
Tessellarium をインストールしてアクセシビリティを許可し、⇧ Shift を押しながらウインドウをドラッグします。レイアウトはエディタ(⌃⌥E)で選択・作成できます。

**macOS 用の FancyZones の代わりはありますか?**  
はい。Tessellarium は同じ発想、つまりドラッグでのスナップと複数ゾーン対応のカスタムゾーンレイアウトを、ネイティブで無料のオープンソース Mac アプリとして提供します。

**49 インチのウルトラワイドモニタを 3 つ以上の領域に分けるには?**  
*中央フォーカス* か *3 / 4 列* のテンプレートを選ぶか、自分でレイアウトを描き、メニューバーからそのモニタに割り当てます。

**Rectangle、Magnet、Moom、Loop との違いは?**  
いずれも優れたツールで、主に半分や 3 分の 1 といった既定の位置を中心に作られています。Tessellarium はモニタごとの自分専用のゾーンレイアウト、ビジュアルエディタ、ドラッグ&ドロップでのスナップを中心に作られており、大画面やウルトラワイドで最も役立ちます。

**複数のモニタで使えますか?**  
はい。ディスプレイごとにレイアウトを持ち、⌃⌥←/→ で最後のゾーンの次は隣のモニタへ移動します。

**データを収集しますか?**  
いいえ。送信するのは最新バージョン番号を GitHub に尋ねる 1 日 1 回の匿名リクエストだけで、オフにもできます。

---

## ライセンス

[MIT](../../LICENSE) © 2026 stelmach-systems

*Tessellarium は独立したプロジェクトです。Microsoft PowerToys FancyZones などのゾーン型ウインドウマネージャに着想を得ていますが、Microsoft とは提携しておらず、Microsoft による承認や後援も受けていません。PowerToys と FancyZones は Microsoft Corporation の商標です。macOS は Apple Inc. の商標です。*
