<div align="center">
  <img src="docs/assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>用于收集链接、图片和文本的 macOS 素材库。</strong></p>
  <p>工作时随手保存参考资料，再用分类、标签和搜索找回。</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT 许可证"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="发布构建工作流状态"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>下载</strong></a> · <a href="https://ssbun.github.io/Seahorse">官网</a> · <a href="#quick-start">快速开始</a></p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="docs/i18n/zh-TW/README.md">繁體中文</a> · <a href="docs/i18n/ja/README.md">日本語</a> · <a href="docs/i18n/ko/README.md">한국어</a> · <a href="docs/i18n/de/README.md">Deutsch</a> · <a href="docs/i18n/fr/README.md">Français</a> · <a href="docs/i18n/es/README.md">Español</a> · <a href="docs/i18n/pt-BR/README.md">Português (Brasil)</a> · <a href="docs/i18n/ru/README.md">Русский</a></p>
</div>

![用于收集链接、图片和文本的 macOS 素材库。](docs/assets/library.png)

<sub>Seahorse 收藏库：集中浏览书签预览、分类与标签。此图为较早的界面展示，工具栏及部分界面可能与当前源码不同。</sub>

<a id="quick-start"></a>

## 安装并保存第一条素材

需要 macOS 15.2 或更高版本。v1.17.0 发布包为 arm64（Apple Silicon），尚未验证 Intel 安装包。

1. 从 [Releases](https://github.com/SSBun/Seahorse/releases/latest) 下载 DMG，打开后将 `Seahorse.app` 拖入 Applications。
2. 启动 Seahorse，在窗口中按 ⌘V 粘贴网址，或用 + 按钮添加素材。确认新条目出现在资料库中。
3. 如需在其他应用中采集，先在 macOS 系统设置中授予辅助功能权限，再返回 Seahorse「设置 → 高级」，确认复制检测已开启。在设定间隔内连续复制相同内容两次；Seahorse 需要保持运行。

若 macOS 阻止启动，先核对下载来源和发布说明，再通过「系统设置 → 隐私与安全性」允许打开。不要把移除隔离属性作为常规安装步骤。

## 可以做什么

- **采集**：保存网页链接、本地或远程图片及文本。链接元数据可提供标题、站点图标和预览图。
- **整理**：使用分类、标签、收藏、智能收藏和回收站。在卡片或紧凑列表中浏览，并搜索已保存素材。
- **阅读与维护**：预览 Markdown，检查书签健康状况。访问限制或网络错误可能使链接处于无法确认状态，不能据此认定链接失效。
- **按需使用 AI**：使用 Agent、单条或批量解析书签、生成封面。在「设置 → AI」连接 Codex，或配置 OpenAI 兼容、Claude 兼容 Provider；自动解析可按需开启。模型权限、网络服务和费用取决于所用账号。
- **保留副本**：选择存储位置、导入浏览器书签 HTML，或导出包含 JSON 数据与本地图片的完整资料库。恢复时需保留完整导出文件夹。

## 当前源码的近期更新

1.16.0 移除了 Firebase 和 npm 安装入口。菜单栏右键菜单改为纯文字并统一左对齐。通过 GitHub Releases 下载 DMG，或在应用内通过 Sparkle 2 检查更新。DMG 未经 Apple 公证。

- **界面与语言**：新应用图标、紧凑的原生设置控件，以及 GitHub Star 徽章。支持英语、简体中文、繁体中文、日语、韩语即时切换，无需重启。
- **工具菜单**：主工具栏的「工具」集中提供批量解析、检查书签链接和封面生成。
- **网页手动验证**：遇到需要验证或登录的网页，可在应用内网页视图中自行完成，再点「使用此网页」，将已加载内容用于元数据或 AI 解析。部分站点仍可能拒绝访问。
- **可搜索导出**：完整导出会额外生成适配手机屏幕的 `index.html`，可在浏览器中搜索书签、按分类或收藏筛选。完整恢复仍需保留 `Data` 与 `Images`。
- **Agent 与 MCP**：内置 Agent 可查找和管理收藏，修改前会请求确认。外部 MCP 客户端可创建、更新及删除资料，只向信任的客户端提供 MCP 令牌。
- **Markdown 笔记**：在条目详情窗口阅读和编辑笔记。

## 配置与数据

「设置 → 基础」包含语言、外观、存储、备份和导入导出；「管理」维护分类和标签；「AI」包含 Provider、解析和 MCP；「高级」包含复制检测、保存反馈和通知；「关于」提供更新检查与更新日志。

导出的 `index.html` 包含书签网址和备注，并通过 Google favicon 服务加载站点图标，因此打开时可能向 Google 发送网站域名。分享前请检查文件内容。

本地资料库使用 `Data` 与 `Images` 目录。网页元数据、远程图片和 AI 请求需要访问网络服务。AI 功能会把相关内容发送给所选 Provider，开启前请了解其数据政策。

当前源码已移除 Firebase 支持。资料库仍使用所选存储位置，并支持完整导出与恢复。

## 版本与限制

截至 2026-12-12 核对的 GitHub 最新版本为 [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0)，已发布变更见[更新日志](CHANGELOG.md)。本 README 以 macOS 应用为主；存在 iOS 源码不代表已有公开的 iOS 下载。

[Raycast 扩展](raycast-extension/README.md) 需从仓库单独安装。

README 翻译不代表应用或专题指南已完整本地化。本次文档修改不能证明安装、性能或 AI 服务的可靠性，也没有新增性能基准结论。

## 指南与开发

[版本记录](CHANGELOG.md) · [架构与代码导航](docs/analysis/SUMMARY.md) · [Raycast 配置](raycast-extension/README.md) · [反馈问题](https://github.com/SSBun/Seahorse/issues)

开发需使用 Xcode 26 或更高版本，包含 Swift 6.2 或更高版本编译器。项目使用 Swift 6 语言模式，最低支持 macOS 15.2。用 Node.js 22.22.2 和 npm 构建 helper，再打开 `Seahorse.xcodeproj`，选择 Seahorse scheme 和 My Mac，配置签名团队后构建。打包另有条件，运行前请阅读 `scripts/create-dmg.sh`。

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

以下命令安装 helper 依赖并编译 TypeScript，不会安装 macOS 应用或生成 DMG。本次文档修改没有重新构建应用。

CI 徽章显示 **Build and Release** 工作流的真实状态。该工作流由版本标签或手动触发，不代表每次提交或每个 PR 都已运行测试。

## 许可证与品牌

Seahorse 采用 [MIT 许可证](LICENSE)。允许使用、修改、分发和商业使用，但须保留版权声明与许可声明。第三方依赖及素材仍受各自许可证与权利约束。
