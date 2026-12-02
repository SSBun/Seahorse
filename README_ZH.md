<div align="center">
  <img src="docs/assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>用于收集链接、图片和文本的 macOS 素材库。</strong></p>
  <p>工作时随手保存参考资料，再用分类、标签和搜索找回。</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT 许可证"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="发布构建工作流状态"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors 尚未开通"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>下载</strong></a> · <a href="https://ssbun.github.io/Seahorse">官网</a> · <a href="#quick-start">快速开始</a></p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="docs/i18n/zh-TW/README.md">繁體中文</a> · <a href="docs/i18n/ja/README.md">日本語</a> · <a href="docs/i18n/ko/README.md">한국어</a> · <a href="docs/i18n/de/README.md">Deutsch</a> · <a href="docs/i18n/fr/README.md">Français</a> · <a href="docs/i18n/es/README.md">Español</a> · <a href="docs/i18n/pt-BR/README.md">Português (Brasil)</a> · <a href="docs/i18n/ru/README.md">Русский</a></p>
</div>

![用于收集链接、图片和文本的 macOS 素材库。](docs/assets/library.png)

<sub>Seahorse 收藏库：集中浏览书签预览、分类与标签。</sub>

<a id="quick-start"></a>

## 安装并保存第一条素材

需要 macOS 15.2 或更高版本。v1.15.1 发布包为 arm64（Apple Silicon），尚未验证 Intel 安装包。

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

## 配置与数据

「设置 → 基本」包含语言、外观、存储、备份和导入导出；「设置 → 高级」包含复制检测和更新；「设置 → AI」包含 Provider、解析和 MCP。

本地资料库使用 `Data` 与 `Images` 目录。网页元数据、远程图片和 AI 请求需要访问网络服务。AI 功能会把相关内容发送给所选 Provider，开启前请了解其数据政策。

## 版本与限制

截至 2026-12-01 核对的 GitHub 最新版本为 **v1.15.1**，已发布变更见[更新日志](CHANGELOG.md)。本 README 以 macOS 应用为主；存在 iOS 源码不代表已有公开的 iOS 下载。

[Raycast 扩展](raycast-extension/README.md) 需要单独本地配置，目前属于工作区内容，不承诺包含在 v1.15.1 DMG 中。不能将当前工作区改动视为已经发布。

README 翻译不代表应用或专题指南已完整本地化。本次文档修改不能证明安装、性能或 AI 服务的可靠性，也没有新增性能基准结论。

## 指南与开发

[版本记录](CHANGELOG.md) · [架构与代码导航](docs/analysis/SUMMARY.md) · [Raycast 配置](raycast-extension/README.md) · [反馈问题](https://github.com/SSBun/Seahorse/issues)

开发需使用兼容的 Xcode，包含 macOS 15.2 或更高版本 SDK。用 Node.js 22.22.2 和 npm 构建 helper，再打开 `Seahorse.xcodeproj`，选择 Seahorse scheme 和 My Mac，配置签名团队后构建。打包另有条件，运行前请阅读 `scripts/create-dmg.sh`。

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

以下命令安装 helper 依赖并编译 TypeScript，不会安装 macOS 应用或生成 DMG。本次文档修改没有重新构建应用。

<a id="support"></a>

## 支持 Seahorse

项目已配置使用 [SSBun](https://github.com/SSBun) 的 **GitHub Sponsors**。该账号尚未开通 Sponsors 页面，当前暂时无法赞助；所有者完成开通后，目标地址为 `https://github.com/sponsors/SSBun`。在此之前，也欢迎通过反馈问题、贡献改进或分享项目来支持 Seahorse。

CI 徽章显示 **Build and Release** 工作流的真实状态。该工作流由版本标签或手动触发，不代表每次提交或每个 PR 都已运行测试。

## 许可证与品牌

Seahorse 采用 [MIT 许可证](LICENSE)。允许使用、修改、分发和商业使用，但须保留版权声明与许可声明。第三方依赖及素材仍受各自许可证与权利约束。
