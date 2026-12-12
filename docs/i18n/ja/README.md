<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>リンク・画像・テキストを集める macOS ライブラリ。</strong></p>
  <p>作業中に参考資料を保存し、カテゴリ、タグ、検索で見つけ直せます。</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT ライセンス"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="リリースビルドの状態"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>ダウンロード</strong></a> · <a href="https://ssbun.github.io/Seahorse">公式サイト</a> · <a href="#quick-start">はじめに</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![リンク・画像・テキストを集める macOS ライブラリ。](../../assets/library.png)

<sub>ブックマークのプレビュー、カテゴリ、タグをまとめて表示する Seahorse ライブラリ。以前の画面のため、ツールバーなどは現在のソースコードと異なる場合があります。</sub>

<a id="quick-start"></a>

## インストールと最初の保存

macOS 15.2 以降が必要です。v1.17.0 の配布物は arm64（Apple Silicon）です。Intel 用インストーラは未検証です。

1. [Releases](https://github.com/SSBun/Seahorse/releases/latest) から DMG をダウンロードして開き、`Seahorse.app` を Applications にドラッグします。
2. Seahorse を起動し、ウインドウで ⌘V を押して URL を貼り付けるか、+ ボタンで項目を追加します。ライブラリに表示されることを確認してください。
3. ほかのアプリから保存するには、まず macOS のシステム設定でアクセシビリティを許可します。その後、Seahorse の設定 → 詳細設定に戻り、コピー検出が有効になっていることを確認してください。設定した時間内に同じ内容を2回コピーします。Seahorse の起動が必要です。

macOS が起動を止めた場合は、入手元とリリース情報を確認してから、システム設定 → プライバシーとセキュリティで許可してください。隔離属性の削除を通常の手順にはしません。

## できること

- **収集**：Web リンク、ローカルまたはリモートの画像、テキストを保存します。リンクのメタデータからタイトル、favicon、プレビューを取得できます。
- **整理**：カテゴリ、タグ、お気に入り、Smart Collections、ゴミ箱を使えます。カードやコンパクトなリストで閲覧し、保存済みの資料を検索できます。
- **閲覧と管理**：Markdown をプレビューし、ブックマークの状態を確認します。アクセス制限やネットワークエラーによる未確認状態は、リンク切れを意味しません。
- **必要に応じて AI を使用**：Agent、個別・一括のブックマーク解析、表紙生成を使えます。設定 → AI で Codex に接続するか、OpenAI 互換または Claude 互換 Provider を設定します。自動解析は任意です。モデルへのアクセス、ネットワークサービス、料金はアカウントに依存します。
- **コピーを保管**：保存先の選択、ブラウザのブックマーク HTML の読み込み、JSON とローカル画像を含むライブラリ全体の書き出しができます。復元用に書き出しフォルダ全体を保管してください。

## 現在のソースコードでの更新

1.16.0 では Firebase と npm インストーラを削除しました。メニューバーの右クリックメニューはアイコンなしの左揃えになりました。DMG は GitHub Releases からダウンロードでき、アプリ内では Sparkle 2 で更新を確認できます。DMG は Apple の公証を受けていません。

- **画面と言語**：新しいアプリアイコン、コンパクトなネイティブ設定コントロール、GitHub Star バッジ。英語、簡体字中国語、繁体字中国語、日本語、韓国語を再起動なしで切り替えられます。
- **ツールメニュー**：メインツールバーの「ツール」から一括解析、ブックマークのリンク確認、カバー生成を開けます。
- **Web ページの手動認証**：認証やログインが必要なページは、アプリ内の Web ビューで自分で操作します。「このページを使用」を押すと、読み込んだ内容をメタデータ取得や AI 解析に使えます。一部のサイトでは引き続きアクセスを拒否される場合があります。
- **検索できる書き出し**：ライブラリ全体の書き出しには、モバイル画面にも対応した `index.html` が加わります。ブラウザでブックマークを検索し、カテゴリやお気に入りで絞り込めます。完全な復元には `Data` と `Images` も保管してください。
- **Agent と MCP**：内蔵 Agent でライブラリを検索・管理できます。変更を適用する前に確認が求められます。外部 MCP クライアントはデータの作成・更新・削除ができるため、MCP トークンは信頼するクライアントにだけ渡してください。
- **Markdown ノート**：項目の詳細ウインドウでノートを閲覧・編集できます。

## 設定とデータ

設定の「基本」には言語、外観、保存先、バックアップ、読み込み・書き出しがあります。「管理」はカテゴリとタグ、「AI」は Provider、解析、MCP、「詳細設定」はコピー検出、保存時のフィードバック、通知です。「このアプリについて」から更新確認と変更履歴を開けます。

書き出した `index.html` にはブックマークの URL とメモが含まれます。サイトアイコンは Google の favicon サービスから取得するため、開くとサイトのドメインが Google に送信される場合があります。共有前に内容を確認してください。

ローカルライブラリは `Data` と `Images` を使います。Web メタデータ、リモート画像、AI リクエストはネットワークサービスを使用します。AI は関連する内容を選択した Provider に送信するため、有効にする前にデータポリシーを確認してください。

現在のソースコードでは Firebase のサポートを終了しました。ライブラリは引き続き指定した保存先を使用し、ライブラリ全体の書き出しと復元に対応しています。

## バージョンと制限

2026-12-12 に確認した GitHub の最新リリースは [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0) です。公開済みの変更は[変更履歴](../../../CHANGELOG.md)にあります。この README は macOS アプリが対象です。iOS ソースの存在は iOS 版の公開を意味しません。

[Raycast 拡張](../../../raycast-extension/README.md)はリポジトリから別途インストールします。

README の翻訳はアプリやガイドの完全な翻訳を保証しません。今回の文書変更は、インストール、性能、AI サービスの信頼性を検証するものではなく、新しいベンチマークもありません。

## ガイドと開発

[変更履歴](../../../CHANGELOG.md) · [構造とコード案内](../../analysis/SUMMARY.md) · [Raycast 設定](../../../raycast-extension/README.md) · [問題の報告](https://github.com/SSBun/Seahorse/issues)

開発には Swift 6.2 以降を含む Xcode 26 以降が必要です。プロジェクトは Swift 6 言語モードを使用し、macOS 15.2 以降を対象とします。Node.js 22.22.2 と npm で helper をビルドし、`Seahorse.xcodeproj` を開きます。Seahorse scheme と My Mac を選択し、署名チームを設定してビルドします。配布物の作成には追加条件があるため、先に `scripts/create-dmg.sh` を確認してください。

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

以下のコマンドは helper の依存関係をインストールし、TypeScript をコンパイルします。macOS アプリのインストールや DMG 作成は行いません。今回の文書変更ではアプリを再ビルドしていません。

CI バッジは **Build and Release** ワークフローの実際の状態を表示します。このワークフローはバージョンタグまたは手動で実行され、すべてのコミットや PR のテスト実施を示すものではありません。

## ライセンスとブランド

Seahorse は [MIT ライセンス](../../../LICENSE)で提供されます。著作権表示と許諾表示を保持することを条件に、商用を含む使用、変更、再配布が可能です。第三者の依存ライブラリや素材には、それぞれのライセンスと権利が適用されます。
