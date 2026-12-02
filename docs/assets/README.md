# README 品牌与展示素材

所有 README 共用此目录。沿用既有 Seahorse 品牌，不改变应用图标或网站。

| 素材 | 用途与来源 |
| --- | --- |
| [logo.png](logo.png) | 1024 × 1024，直接复用应用 `AppIcon.appiconset/icon_512x512@2x.png`；原始文件仍保留在应用资源目录。 |
| [library.png](library.png) | 3990 × 2530，用户于 2026-12-02 指定的 PNG 展示图。直接复制原始文件，不缩放、不重压缩、不重新合成；本轮未独立核实图中应用版本，不沿用旧图的 v1.15.1 版本声明。 |
| [app-window.png](app-window.png) | 上一版展示图的原始窗口，2560 × 1520；保留供前轮验证记录引用，当前 README 展示图不由它生成。来源为 v1.15.1（build 16）的独立示例资料库窗口。 |
| [library.svg](library.svg) | 上一版1680 × 1120排版源文件，引用 `app-window.png`；保留供前轮验证记录引用，与当前用户指定的 `library.png` 无导出关系。 |
| [social-preview.svg](social-preview.svg) | 1280 × 640，可编辑封面源文件。嵌入同一应用图标，使用海蓝色背景、项目名称及简短定位；图标未重新生成。 |
| [social-preview.png](social-preview.png) | 1280 × 640，从 SVG 栅格化的上传副本。 |

## GitHub Social preview

**状态**：已于 2026-12-02 配置 GitHub Social preview，并核对实际分享图片。

通过仓库 Settings → General → Social preview 上传 `social-preview.png` 后，公开仓库页面的 `og:image` 与 `twitter:image` 均指向[已上传的海马封面](https://repository-images.githubusercontent.com/1110304379/5ef399b3-66f4-426a-b3cb-45bb63ef646b)。下载图片的 SHA-256 与本地 PNG 完全一致：`4ec7e6409913c8aca459cb3317850cb1437a42d7970eadda05a548dd42f2e0e7`。已目视确认图像正确。

后续替换封面时，需重新上传并核对元数据及返回图片；更新仓库文件本身不会替换 GitHub 托管的分享图。第三方平台的缩略图缓存可能稍后刷新。

GitHub 官方要求参见[自定义仓库社交媒体预览](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/customizing-your-repositorys-social-media-preview)。1280 × 640 使用 2:1 比例，关键信息留在画面内部。

## 展示图与入口维护

- 当前 README 使用用户指定的3990 × 2530原图，SHA-256 为 `5a9fbad4ec83ab60360fbb46c553e40e13fd78af424b360e140e957cad56f5cb`。图片本身已包含背景和窗口，直接使用原图；不要通过旧 `library.svg` 重新导出而覆盖它。
- 上一版示例库窗口拍摄于2026-12-02，应用版本为v1.15.1（build 16）。临时副本使用独立 bundle ID 和本地 ad hoc 签名，未修改产品源码、原应用包或运行中的用户应用，拍摄后已退出。其原始窗口及SVG仅保留供前轮验证引用。
- 上一版示例库含6条公开链接、2张项目示例图片及1条笔记，六张文字几何封面为自制，图片条目复用 `coverExampleMinimal` 与 `coverExampleGeometric`。这些说明不适用于当前用户提供的展示图，十种 README 的图注已同步更新。
- `.github/FUNDING.yml` 的 GitHub Sponsors 目标为 `SSBun`。2026-12-02 核对时，该账号 `hasSponsorsListing=false`，因此首屏赞助徽章链接到本地支持说明并标为尚未开通，未添加一个声称可收款的失效链接。账号开通后，应核对 `https://github.com/sponsors/SSBun` 并同步十种语言的状态与徽章。
- CI 徽章读取 `.github/workflows/build.yml` 的实时结果，标记为 `CI (release)`；当前工作流仅由版本标签或手动触发。Swift 5 徽章对应工程 `SWIFT_VERSION=5.0`，不等同于构建机器的编译器版本。

## 维护约定

- 简体中文权威入口仍为根目录 `README_ZH.md`，不创建竞争副本。
- 根目录 `README.md` 为英文，其余八种语言位于 `docs/i18n/`。十种语言必须同时维护功能、要求、限制及安装步骤。
- 语言导航顺序固定为 English、简体中文、繁體中文、日本語、한국어、Deutsch、Français、Español、Português (Brasil)、Русский。
- 文档版本核对日期为 2026-12-01；当日 GitHub 最新 Release 为 v1.15.1。当前工作区内容不等于已发布内容。
- 本目录中的项目自有素材适用根目录 [MIT 许可证](../../LICENSE)。第三方素材与截图中的第三方内容仍保留各自的许可证及权利。
