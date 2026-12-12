<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>用於收集連結、圖片與文字的 macOS 素材庫。</strong></p>
  <p>工作時隨手儲存參考資料，再透過分類、標籤與搜尋找回。</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT 授權條款"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="發布建置工作流程狀態"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>下載</strong></a> · <a href="https://ssbun.github.io/Seahorse">官網</a> · <a href="#quick-start">快速開始</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![用於收集連結、圖片與文字的 macOS 素材庫。](../../assets/library.png)

<sub>Seahorse 收藏庫：集中瀏覽書籤預覽、分類與標籤。此圖為較早的介面展示，工具列及部分介面可能與目前原始碼不同。</sub>

<a id="quick-start"></a>

## 安裝並儲存第一筆素材

需要 macOS 15.2 或更新版本。v1.17.0 發布套件為 arm64（Apple Silicon），尚未驗證 Intel 安裝套件。

1. 從 [Releases](https://github.com/SSBun/Seahorse/releases/latest) 下載 DMG，開啟後將 `Seahorse.app` 拖入 Applications。
2. 啟動 Seahorse，在視窗中按 ⌘V 貼上網址，或用 + 按鈕新增素材。確認新項目出現在資料庫中。
3. 若要在其他應用程式中收集，先在 macOS 系統設定中授予輔助使用權限，再返回 Seahorse「設定 → 進階」，確認複製偵測已啟用。在設定間隔內連續複製相同內容兩次；Seahorse 需要持續執行。

若 macOS 阻止啟動，先核對下載來源與發布說明，再透過「系統設定 → 隱私權與安全性」允許開啟。不要將移除隔離屬性當作一般安裝步驟。

## 可以做什麼

- **收集**：儲存網頁連結、本機或遠端圖片與文字。連結中繼資料可提供標題、網站圖示與預覽圖。
- **整理**：使用分類、標籤、收藏、智慧型收藏與垃圾桶。在卡片或精簡列表中瀏覽，並搜尋已儲存素材。
- **閱讀與維護**：預覽 Markdown，檢查書籤狀況。存取限制或網路錯誤可能使連結無法確認，不能據此判定連結失效。
- **按需使用 AI**：使用 Agent、單筆或批次解析書籤、產生封面。在「設定 → AI」連接 Codex，或設定 OpenAI 相容、Claude 相容 Provider；可按需啟用自動解析。模型權限、網路服務與費用取決於使用的帳號。
- **保留副本**：選擇儲存位置、匯入瀏覽器書籤 HTML，或匯出包含 JSON 資料與本機圖片的完整資料庫。還原時需保留完整匯出資料夾。

## 目前原始碼的近期更新

1.16.0 移除了 Firebase 與 npm 安裝入口。選單列的右鍵選單改為純文字並統一靠左對齊。可從 GitHub Releases 下載 DMG，或在應用程式內透過 Sparkle 2 檢查更新。DMG 未經 Apple 公證。

- **介面與語言**：新應用程式圖示、精簡的原生設定控制項，以及 GitHub Star 徽章。支援英語、簡體中文、繁體中文、日語與韓語即時切換，無須重新啟動。
- **工具選單**：主工具列的「工具」集中提供批次解析、檢查書籤連結與封面生成。
- **網頁手動驗證**：遇到需要驗證或登入的網頁，可在應用程式內的網頁檢視中自行完成，再按「使用此網頁」，將已載入內容用於中繼資料或 AI 解析。部分網站仍可能拒絕存取。
- **可搜尋匯出**：完整匯出會額外產生適合手機螢幕的 `index.html`，可在瀏覽器中搜尋書籤，依分類或收藏篩選。完整還原仍須保留 `Data` 與 `Images`。
- **Agent 與 MCP**：內建 Agent 可搜尋及管理收藏，修改前會要求確認。外部 MCP 用戶端可建立、更新及刪除資料，只向信任的用戶端提供 MCP 權杖。
- **Markdown 筆記**：在項目詳細資訊視窗閱讀與編輯筆記。

## 設定與資料

「設定 → 基本」包含語言、外觀、儲存、備份與匯入匯出；「管理」維護分類與標籤；「AI」包含 Provider、解析與 MCP；「進階」包含複製偵測、儲存回饋與通知；「關於」提供更新檢查與更新日誌。

匯出的 `index.html` 包含書籤網址與備註，並透過 Google favicon 服務載入網站圖示，因此開啟時可能向 Google 傳送網站網域。分享前請檢查檔案內容。

本機資料庫使用 `Data` 與 `Images` 目錄。網頁中繼資料、遠端圖片與 AI 請求需要存取網路服務。AI 功能會將相關內容傳送給所選 Provider，啟用前請了解其資料政策。

目前原始碼已移除 Firebase 支援。資料庫仍使用選定的儲存位置，並支援完整匯出與還原。

## 版本與限制

截至 2026-12-12 核對的 GitHub 最新版本為 [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0)，已發布變更見[更新日誌](../../../CHANGELOG.md)。本 README 以 macOS 應用程式為主；存在 iOS 原始碼不代表已有公開的 iOS 下載。

[Raycast 擴充功能](../../../raycast-extension/README.md) 需從儲存庫另外安裝。

README 翻譯不代表應用程式或專題指南已完整在地化。本次文件修改不能證明安裝、效能或 AI 服務的可靠性，也沒有新增效能基準結論。

## 指南與開發

[版本紀錄](../../../CHANGELOG.md) · [架構與程式碼導覽](../../analysis/SUMMARY.md) · [Raycast 設定](../../../raycast-extension/README.md) · [回報問題](https://github.com/SSBun/Seahorse/issues)

開發需使用 Xcode 26 或更新版本，包含 Swift 6.2 或更新版本編譯器。專案使用 Swift 6 語言模式，最低支援 macOS 15.2。用 Node.js 22.22.2 與 npm 建置 helper，再開啟 `Seahorse.xcodeproj`，選擇 Seahorse scheme 與 My Mac，設定簽署團隊後建置。封裝另有條件，執行前請閱讀 `scripts/create-dmg.sh`。

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

以下命令安裝 helper 相依套件並編譯 TypeScript，不會安裝 macOS 應用程式或產生 DMG。本次文件修改沒有重新建置應用程式。

CI 徽章顯示 **Build and Release** 工作流程的真實狀態。該流程由版本標籤或手動觸發，不代表每次提交或每個 PR 都已執行測試。

## 授權與品牌

Seahorse 採用 [MIT 授權條款](../../../LICENSE)。允許使用、修改、散布與商業使用，但須保留著作權聲明與授權聲明。第三方相依套件與素材仍受各自授權條款及權利約束。
