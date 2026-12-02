# README 品牌与展示素材

所有 README 共用此目录。沿用既有 Seahorse 品牌，不改变应用图标或网站。

| 素材 | 用途与来源 |
| --- | --- |
| [logo.png](logo.png) | 1024 × 1024，直接复用应用 `AppIcon.appiconset/icon_512x512@2x.png`；原始文件仍保留在应用资源目录。 |
| [library.png](library.png) | 1600 × 310，取自根目录 `snapshot.png` 的上部真实界面。原文件实际为 JPEG；输出已转换为 PNG。裁剪移除了包含内部文件名的卡片，未合成或改写界面。原截图没有记录版本，不能作为当前发布版或工作区行为的验证证据。 |
| [social-preview.svg](social-preview.svg) | 1280 × 640，可编辑封面源文件。嵌入同一应用图标，使用海蓝色背景、项目名称及简短定位；图标未重新生成。 |
| [social-preview.png](social-preview.png) | 1280 × 640，从 SVG 栅格化的上传副本。 |

## GitHub Social preview

**状态**：已于 2026-12-02 配置 GitHub Social preview，并核对实际分享图片。

通过仓库 Settings → General → Social preview 上传 `social-preview.png` 后，公开仓库页面的 `og:image` 与 `twitter:image` 均指向[已上传的海马封面](https://repository-images.githubusercontent.com/1110304379/5ef399b3-66f4-426a-b3cb-45bb63ef646b)。下载图片的 SHA-256 与本地 PNG 完全一致：`4ec7e6409913c8aca459cb3317850cb1437a42d7970eadda05a548dd42f2e0e7`。已目视确认图像正确。

后续替换封面时，需重新上传并核对元数据及返回图片；更新仓库文件本身不会替换 GitHub 托管的分享图。第三方平台的缩略图缓存可能稍后刷新。

GitHub 官方要求参见[自定义仓库社交媒体预览](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/customizing-your-repositorys-social-media-preview)。1280 × 640 使用 2:1 比例，关键信息留在画面内部。

## 维护约定

- 简体中文权威入口仍为根目录 `README_ZH.md`，不创建竞争副本。
- 根目录 `README.md` 为英文，其余八种语言位于 `docs/i18n/`。十种语言必须同时维护功能、要求、限制及安装步骤。
- 语言导航顺序固定为 English、简体中文、繁體中文、日本語、한국어、Deutsch、Français、Español、Português (Brasil)、Русский。
- 文档版本核对日期为 2026-12-01；当日 GitHub 最新 Release 为 v1.15.1。当前工作区内容不等于已发布内容。
- 本目录中的项目自有素材适用根目录 [MIT 许可证](../../LICENSE)。第三方素材与截图中的第三方内容仍保留各自的许可证及权利。
