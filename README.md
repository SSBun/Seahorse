<div align="center">
  <img src="docs/assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>A macOS library for links, images, and text.</strong></p>
  <p>Save references while you work. Use categories, tags, and search to find them again.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT License"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Release build workflow status"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Download</strong></a> · <a href="https://ssbun.github.io/Seahorse">Website</a> · <a href="#quick-start">Quick start</a></p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="docs/i18n/zh-TW/README.md">繁體中文</a> · <a href="docs/i18n/ja/README.md">日本語</a> · <a href="docs/i18n/ko/README.md">한국어</a> · <a href="docs/i18n/de/README.md">Deutsch</a> · <a href="docs/i18n/fr/README.md">Français</a> · <a href="docs/i18n/es/README.md">Español</a> · <a href="docs/i18n/pt-BR/README.md">Português (Brasil)</a> · <a href="docs/i18n/ru/README.md">Русский</a></p>
</div>

![A macOS library for links, images, and text.](docs/assets/library.png)

<sub>Seahorse library with bookmark previews, categories, and tags. This earlier capture can differ from the current toolbar and interface.</sub>

<a id="quick-start"></a>

## Install and save your first item

Requires macOS 15.2 or later. The v1.17.0 release artifact is arm64 (Apple Silicon); an Intel installer has not been verified.

1. Download the DMG from [Releases](https://github.com/SSBun/Seahorse/releases/latest), open it, and drag `Seahorse.app` to Applications.
2. Launch Seahorse. In its window, paste a URL with ⌘V, or use the + button to add an item. Check that it appears in the library.
3. To save from other apps, first grant Accessibility permission in macOS System Settings. Then return to Settings → Advanced in Seahorse and make sure copy detection is enabled. Copy the same content twice within the configured interval. Seahorse must be running.

If macOS blocks launch, check the download source and the release information before allowing it in System Settings → Privacy & Security. Do not remove quarantine as a routine installation step.

## What you can do

- **Capture**：Save web links, local or remote images, and text. Link metadata can provide a title, favicon, and preview.
- **Organize**：Use categories, tags, favorites, Smart Collections, and Trash. Browse cards or a compact list; search your saved material.
- **Read and maintain**：Preview Markdown and check bookmark health. Access restrictions or network errors can leave a link unconfirmed; they do not prove that it is dead.
- **Use AI when needed**：Use an Agent, parse bookmarks individually or in batches, and generate covers. In Settings → AI, connect Codex or configure an OpenAI-compatible or Claude-compatible provider. Enable automatic parsing only if wanted. Model access, network service, and provider charges depend on your account.
- **Keep a copy**：Choose a storage location, import browser bookmark HTML, or export a full library with JSON data and local images. Keep the complete export folder for restoration.

## Recent changes in the current source

Version 1.16.0 removes Firebase and the npm installer, and aligns the menu bar context menu by removing its icons. Download the DMG from GitHub Releases or check for updates in the app with Sparkle 2. The DMG is not notarized by Apple.

- **Interface and languages**: A new app icon, compact native settings, and a GitHub Star badge. Switch between English, Simplified Chinese, Traditional Chinese, Japanese, and Korean without restarting.
- **Tools menu**: Open batch parsing, bookmark link checks, and cover generation from **Tools** in the main toolbar.
- **Website verification**: If a page needs verification or sign-in, complete it yourself in the app's web view. Select **Use this page** to use the loaded content for metadata or AI parsing. Some sites can still refuse access.
- **Searchable export**: A full export also creates a mobile-friendly `index.html`. Search bookmarks and filter by category or favorites in a browser. Keep `Data` and `Images` for full library restoration.
- **Agent and MCP**: The built-in Agent can search and manage your library. It asks for confirmation before it changes data. External MCP clients can create, update, and delete library data; give the MCP token only to clients you trust.
- **Markdown notes**: Read and edit notes in the item detail window.

## Configuration and data

Settings → Basic contains language, appearance, storage, backup, and import/export controls. Organization manages categories and tags. AI contains provider, parsing, and MCP controls. Advanced contains copy detection, save feedback, and notifications. About contains update checks and the changelog.

The exported `index.html` contains bookmark URLs and notes. It loads site icons from Google's favicon service, so opening it can send site domains to Google. Review the contents before sharing the file.

The local library uses `Data` and `Images` directories. Web metadata, remote images, and AI requests use network services. AI features send relevant content to the selected provider; review its data policy before enabling them.

Firebase support has been removed from the current source. The library still uses the configured storage location and supports full export and restore.

## Versions and limits

The latest GitHub release checked on 2026-12-12 is [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0). See the [changelog](CHANGELOG.md) for released changes. This README focuses on the macOS app; iOS source does not imply a published iOS download.

The [Raycast extension](raycast-extension/README.md) is installed separately from the repository.

README translations do not guarantee complete app or guide localization. This documentation change does not establish installation, performance, or AI service reliability; no new benchmarks are claimed.

## Guides and development

[Release history](CHANGELOG.md) · [Architecture and code navigation](docs/analysis/SUMMARY.md) · [Raycast setup](raycast-extension/README.md) · [Report a problem](https://github.com/SSBun/Seahorse/issues)

For development, use Xcode 26 or later with Swift 6.2 or later. The project uses Swift 6 language mode and targets macOS 15.2 or later. Build the helper with Node.js 22.22.2 and npm, then open `Seahorse.xcodeproj`, select the Seahorse scheme and My Mac, set your signing team, and build. Packaging has additional requirements; inspect `scripts/create-dmg.sh` before running it.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

These commands install helper dependencies and compile its TypeScript. They do not install the macOS app or create a DMG. A fresh app build was not run for this documentation change.

The CI badge shows the actual **Build and Release** workflow status. This workflow runs for version tags or manual dispatch; it does not indicate that every commit or pull request was tested.

## License and brand

Seahorse is licensed under the [MIT License](LICENSE). You may use, modify, and distribute it, including commercially, provided you retain the copyright and permission notices. Third-party dependencies and materials retain their own licenses and rights.
