# README 品牌与展示素材

12 份受维护 README 包括十种主文档，以及 Raycast 和本目录说明。主文档与 Raycast README 共用此处的当前图标；沿用应用已有品牌，不修改应用图标、扩展运行资源或网站。

## 当前素材

| 素材 | 用途与来源 |
| --- | --- |
| [logo.png](logo.png) | 1024 × 1024，直接复制当前应用 `AppIcon.appiconset/icon_512x512@2x.png`。与应用源图字节相同，SHA-256 为 `db25b505642595a8d2f874d0e3726a944b6125438a7d73c10c48ba65fe5bcca2`。各语言 README 和 Raycast README 使用同一文件。 |
| [library.png](library.png) | 3990 × 2530，用户于 2026-12-02 指定的原始 PNG 展示图。保留字节与路径，不缩放、不重压缩、不合成新界面。它是较早的界面展示，当前工具栏与控件可能不同；十种 README 图注已说明，不标作当前版本截图。 |
| [social-preview.svg](social-preview.svg) | 1280 × 640，内嵌当前纸感插画 PNG 的自包含 SVG 包装；不包含可单独编辑的文字或插画图层。旧版可编辑排版保存在本次任务备份中。 |
| [social-preview.png](social-preview.png) | 1280 × 640，用户于 2026-12-11 选定的第 3 款纸感收藏插画，与候选 PNG 字节相同。SHA-256 为 `e932de1d3a9b05cfa597bc3f14924a92a38ad575c5f29640343a6603869cf795`。 |
| [social-preview.jpg](social-preview.jpg) | 1280 × 640，高质量 JPEG 上传副本，554056 字节，满足 GitHub 页面标示的 1 MB 大小限制。SHA-256 为 `74dba3e14bced2e3293a682aa368d2f5b7d427735105254bd32cbd3f2c93efa3`。 |
| [app-window.png](app-window.png) | 旧版 2560 × 1520 原始窗口，来自 v1.15.1（build 16）的独立示例库；仅保留供历史验证引用。 |
| [library.svg](library.svg) | 旧版 1680 × 1120 排版源，引用 `app-window.png`；不用于生成当前 `library.png`，也不随本次更新重写。 |

## GitHub Social preview

**本地状态**：封面已于 2026-12-11 改为用户选定的第 3 款纸感收藏插画，尺寸为 1280 × 640。保留完整 PNG，另行导出适合上传的 JPEG。它是品牌插画，图标经模型参考重绘，不是真实应用截图。

**远程状态**：第 3 款已上传。2026-12-11 核对公开仓库，`og:image` 与 `twitter:image` 均指向[纸感插画封面](https://repository-images.githubusercontent.com/1110304379/ec5f5853-5e23-462d-b78f-b74970099d03)。实际返回图片与本地 `social-preview.jpg` 字节相同，SHA-256 为 `74dba3e14bced2e3293a682aa368d2f5b7d427735105254bd32cbd3f2c93efa3`。

以后更换封面时，需在仓库 Settings → General → Social preview 上传满足当前限制的图片副本，再核对 `og:image`、`twitter:image` 和实际返回图片。更新本地文件或推送仓库不会自动替换 GitHub 托管的 Social preview；第三方缩略图缓存可能还需等待刷新。

本次替换前的 PNG、可编辑 SVG 与说明保存在[旧版备份](../../tasks/artifacts/adopt-paper-poster-and-save-styles/before/)。原始生成图与其他候选继续保存在[六款风格素材](../../tasks/artifacts/explore-social-poster-styles/)。

GitHub 官方要求参见[自定义仓库社交媒体预览](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/customizing-your-repositorys-social-media-preview)。封面使用 2:1 比例，关键信息保留在画面内部。

## 展示图与事实边界

- 当前主展示图 SHA-256 保持 `5a9fbad4ec83ab60360fbb46c553e40e13fd78af424b360e140e957cad56f5cb`。不要通过旧 `library.svg` 重新导出覆盖它，也不要把隔离预览或设计原型伪装成真实主窗口截图。
- 旧示例库包含公开链接、项目示例图片和笔记，窗口拍摄及临时应用副本的说明仅适用于历史 `app-window.png`，不适用于用户提供的 `library.png`。
- CI 徽章读取 `.github/workflows/build.yml` 的实时状态并标记 `CI (release)`；工作流由版本标签或手动触发，不代表每次提交或 PR 均已测试。
- Swift 6 徽章对应当前工程的 `SWIFT_VERSION=6.0` 语言模式；开发环境要求另以工程和 CI 为准，不能从徽章推断编译器精确版本。
- GitHub 已发布 [v1.16.0](https://github.com/SSBun/Seahorse/releases/tag/v1.16.0)。十种主 README 已同步安装条件与分发说明；展示图沿用上表标注的来源。

## 维护约定

- 英文入口为根目录 [README.md](../../README.md)，简体中文权威入口为 [README_ZH.md](../../README_ZH.md)；其余八种语言沿用 `docs/i18n/`，不新建竞争副本。
- 语言导航顺序固定为 English、简体中文、繁體中文、日本語、한국어、Deutsch、Français、Español、Português (Brasil)、Русский。十种版本同时维护功能、要求、限制及使用说明。
- 应用界面当前提供英语、简体中文、繁体中文、日语和韩语五种语言。README 的十种语言不表示应用拥有十种界面语言。
- 新增功能说明须核对实际入口：主工具栏的 Tools、设置中的 Basic／Organization／AI／Advanced／About，以及对应服务调用。网页验证由用户手动完成；HTML 导出包含网址和备注并在线加载 Google 站点图标；内置 Agent 只读，外部 MCP 则有写入与删除工具。
- Raycast 文档复用此目录的新图标；扩展运行时的 `assets/seahorse.png` 是独立资源，本次没有修改。
- 本目录项目自有素材适用根目录 [MIT 许可证](../../LICENSE)。第三方素材与截图内容保留各自的许可证及权利。
