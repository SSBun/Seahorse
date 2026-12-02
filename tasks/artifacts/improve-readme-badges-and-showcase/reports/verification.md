# README 徽章、赞助与展示图验证

日期：2026-12-02。本轮只改文档、展示素材与本地 GitHub Funding 配置，不提交、推送或修改远程设置。

## 徽章与赞助

- 十种 README 均补充 Swift 5、MIT、`CI (release)` 动态徽章与 Sponsor 状态入口。Swift 5 对应工程 `SWIFT_VERSION=5.0`；MIT 链接到根目录 `LICENSE`。
- CI 读取实际 `.github/workflows/build.yml`，对应现有 **Build and Release** 工作流。它由版本标签及手动触发，并非每个提交或 PR 的测试状态。实际新徽章响应为 HTTP 200，CI 标题当前返回 `CI (release): failing`；GitHub API 最近一次发布运行的结论为 cancelled。没有伪造 passing，也没有为改变颜色而触发或修改工作流。
- `.github/FUNDING.yml` 将 GitHub Sponsors 目标配置为 `SSBun`。两次 GraphQL 核对均返回 `hasSponsorsListing=false`、`sponsorsListing=null`，因此当前实际赞助不可用。
- 首屏 Sponsor 徽章明确写为 `not open yet`，点击进入本地支持说明。十语说明均明确账号尚未开通，并保留未来目标地址；未添加一个假称可收款的失效外链。真正开通需账号所有者在 GitHub Sponsors 完成账户设置，不在此次本地文档范围内。
- 四种新增徽章直接请求均返回 HTTP 200；SVG 的实际标题保存在证据中。最初默认请求头曾返回 403，使用普通浏览器 User-Agent 后请求成功；浏览器实际加载亦已通过。

## 真实应用展示

- 应用为 v1.15.1（build 16）。本地 DMG SHA-256 为 `b736913f257e66f985280763b29ed823fc31776ac601b36ff554f592d8c46349`，与 GitHub Release 资产 API 的摘要一致；只读挂载 DMG 后，包内可执行文件与截图源应用完整字节一致。
- 从该应用复制临时副本，只改 bundle ID 并作本地 ad hoc 重签，以独立 `CFFIXED_USER_HOME` 临时用户目录隔离资料库和偏好，关闭复制检测。未改产品源码、原应用包或用户收藏；原用户应用进程全程保留，临时应用拍完后已退出。
- 示例库包含6条公开链接、2张项目既有示例图片及1条自写笔记。六张书签封面为本次自制文字与几何 SVG，并非网站自动抓取结果；图片条目复用项目 `coverExampleMinimal` 与 `coverExampleGeometric` 素材。
- 原始窗口为1280 × 760点，原生窗口截图 PNG 为2560 × 1520，完整保留侧栏、工具栏与九张卡片。
- `library.svg` 只在窗口外添加浅海绿色背景、留白和阴影，输出1680 × 1120的 `library.png`，不改写应用控件或合成未实现界面。README 图注说明版本、示例库及展示封面，素材维护说明保留来源。
- 目视检查原始窗口、排版图和明暗主题页面，没有私人收藏、文件路径、账号资料或凭据出现在展示图中。

## 文档与呈现

- 十份 README 均通过 GitHub Markdown API（GFM 模式、仓库上下文 `SSBun/Seahorse`）服务端渲染，均有7章、10个语言导航、9张图片。
- 按各文件实际目录检查本地文档、图片和许可证链接；支持及快速开始锚点存在。GitHub 会为自定义 ID 添加 `user-content-` 前缀，浏览器检查使用实际渲染后的 ID。
- 浏览器采用该 GFM 结果和 `github-markdown-css`，检查英文浅色与中文深色桌面呈现，并对十种语言逐一检查390px宽度：均加载9/9图片，无页面横向溢出，支持说明目标及明确未开通的 Sponsors 徽章存在。
- 首次 Sponsors 选择器检查使用了无意义的空字符串属性匹配，产生 false；修正为核对实际 `data-canonical-src` 与 `#support` 后，十份全部通过。这是检查器修正，未掩盖产品失败。
- `git diff --check` 通过。应用源码、工程配置、CI 工作流和现有 Social preview 图片没有本轮改动。

## 验证边界

- GitHub Sponsors 收款功能仍需所有者开通，不能将本地 FUNDING 配置写成已激活。
- 没有母语级人工审校；做了事实、结构、链接及重点语义一致性核对。
- 页面检查使用本地 GFM 渲染预览，未提交或推送，不是对已发布 GitHub 页面的验证。
- 本轮复用实际发布应用拍摄，没有重新构建或运行单元测试、项目测试套件；未新增性能或可靠性结论。
- 用户已有后台记忆改动保持原状，不纳入本轮文档交付的实现。

## 证据

- [截图来源、发布包、Sponsors 与徽章响应](../evidence/showcase-and-links.json)
- [十种文档检查与内容哈希](../evidence/readme-checks.json)
- [桌面及十语窄屏检查](../evidence/browser-checks.json)
- [英文浅色预览](../evidence/en-light.png)
- [中文深色预览](../evidence/zh-CN-dark.png)
- [新展示图](../../../../docs/assets/library.png)
- [原始窗口](../../../../docs/assets/app-window.png)
- [素材维护说明](../../../../docs/assets/README.md)
