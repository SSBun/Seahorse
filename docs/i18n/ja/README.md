<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>リンク・画像・テキストを集める macOS ライブラリ。</strong></p>
  <p>作業中に参考資料を保存し、カテゴリ、タグ、検索で見つけ直せます。</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT ライセンス"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="リリースビルドの状態"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors は未開設です"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>ダウンロード</strong></a> · <a href="https://ssbun.github.io/Seahorse">公式サイト</a> · <a href="#quick-start">はじめに</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![リンク・画像・テキストを集める macOS ライブラリ。](../../assets/library.png)

<sub>ブックマークのプレビュー、カテゴリ、タグをまとめて表示する Seahorse ライブラリ。</sub>

<a id="quick-start"></a>

## インストールと最初の保存

macOS 15.2 以降が必要です。v1.15.1 の配布物は arm64（Apple Silicon）です。Intel 用インストーラは未検証です。

1. [Releases](https://github.com/SSBun/Seahorse/releases/latest) から DMG をダウンロードして開き、`Seahorse.app` を Applications にドラッグします。
2. Seahorse を起動し、ウインドウで ⌘V を押して URL を貼り付けるか、+ ボタンで項目を追加します。ライブラリに表示されることを確認してください。
3. ほかのアプリから保存するには、まず macOS のシステム設定でアクセシビリティを許可します。その後、Seahorse の設定 → 詳細に戻り、コピー検出が有効になっていることを確認してください。設定した時間内に同じ内容を2回コピーします。Seahorse の起動が必要です。

macOS が起動を止めた場合は、入手元とリリース情報を確認してから、システム設定 → プライバシーとセキュリティで許可してください。隔離属性の削除を通常の手順にはしません。

## できること

- **収集**：Web リンク、ローカルまたはリモートの画像、テキストを保存します。リンクのメタデータからタイトル、favicon、プレビューを取得できます。
- **整理**：カテゴリ、タグ、お気に入り、Smart Collections、ゴミ箱を使えます。カードやコンパクトなリストで閲覧し、保存済みの資料を検索できます。
- **閲覧と管理**：Markdown をプレビューし、ブックマークの状態を確認します。アクセス制限やネットワークエラーによる未確認状態は、リンク切れを意味しません。
- **必要に応じて AI を使用**：Agent、個別・一括のブックマーク解析、表紙生成を使えます。設定 → AI で Codex に接続するか、OpenAI 互換または Claude 互換 Provider を設定します。自動解析は任意です。モデルへのアクセス、ネットワークサービス、料金はアカウントに依存します。
- **コピーを保管**：保存先の選択、ブラウザのブックマーク HTML の読み込み、JSON とローカル画像を含むライブラリ全体の書き出しができます。復元用に書き出しフォルダ全体を保管してください。

## 設定とデータ

設定 → 基本には言語、外観、保存先、バックアップ、読み込み・書き出しがあります。設定 → 詳細にはコピー検出と更新、設定 → AI には Provider、解析、MCP があります。

ローカルライブラリは `Data` と `Images` を使います。Web メタデータ、リモート画像、AI リクエストはネットワークサービスを使用します。AI は関連する内容を選択した Provider に送信するため、有効にする前にデータポリシーを確認してください。

## バージョンと制限

2026-12-01 に確認した GitHub の最新リリースは **v1.15.1** です。公開済みの変更は[変更履歴](../../../CHANGELOG.md)にあります。この README は macOS アプリが対象です。iOS ソースの存在は iOS 版の公開を意味しません。

[Raycast 拡張](../../../raycast-extension/README.md)は現在のワークスペースにある別途ローカル設定が必要な機能です。v1.15.1 DMG への同梱を保証しません。ワークスペースの変更が公開済みとは限りません。

README の翻訳はアプリやガイドの完全な翻訳を保証しません。今回の文書変更は、インストール、性能、AI サービスの信頼性を検証するものではなく、新しいベンチマークもありません。

## ガイドと開発

[変更履歴](../../../CHANGELOG.md) · [構造とコード案内](../../analysis/SUMMARY.md) · [Raycast 設定](../../../raycast-extension/README.md) · [問題の報告](https://github.com/SSBun/Seahorse/issues)

macOS 15.2 以降の SDK を含む対応 Xcode が必要です。Node.js 22.22.2 と npm で helper をビルドし、`Seahorse.xcodeproj` を開きます。Seahorse scheme と My Mac を選択し、署名チームを設定してビルドします。配布物の作成には追加条件があるため、先に `scripts/create-dmg.sh` を確認してください。

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

以下のコマンドは helper の依存関係をインストールし、TypeScript をコンパイルします。macOS アプリのインストールや DMG 作成は行いません。今回の文書変更ではアプリを再ビルドしていません。

<a id="support"></a>

## Seahorse を支援する

支援先として [SSBun](https://github.com/SSBun) の **GitHub Sponsors** を設定しています。ただし、アカウントの Sponsors ページはまだ開設されておらず、現在は支援できません。所有者が設定を完了すると、支援先は `https://github.com/sponsors/SSBun` になります。それまでは、不具合の報告、改善への貢献、プロジェクトの紹介でも支援できます。

CI バッジは **Build and Release** ワークフローの実際の状態を表示します。このワークフローはバージョンタグまたは手動で実行され、すべてのコミットや PR のテスト実施を示すものではありません。

## ライセンスとブランド

Seahorse は [MIT ライセンス](../../../LICENSE)で提供されます。著作権表示と許諾表示を保持することを条件に、商用を含む使用、変更、再配布が可能です。第三者の依存ライブラリや素材には、それぞれのライセンスと権利が適用されます。
