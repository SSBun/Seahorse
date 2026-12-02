# README 重构验证记录

核对日期：2026-12-01。范围为十种 README 与 `docs/assets`；未修改应用逻辑、工程配置、网站、远程设置或发布内容。

## 已观察结果

- 根目录英文与简体中文，以及 `docs/i18n/` 下繁体中文、日语、韩语、德语、法语、西班牙语、巴西葡萄牙语、俄语，共十个完整版本。各版本均有相同六章、五组功能、十个语言入口和相同构建命令。
- 按每个 README 所在目录解析本地链接与图片，全部目标存在。每份文档均保留系统、架构、版本、Provider、数据目录与许可证等关键事实。
- 十份文档均调用 GitHub Markdown API（`mode=gfm`、仓库上下文 `SSBun/Seahorse`）获得实际服务端渲染结果；这不是把 Markdown 当作普通 HTML 预览。
- 浏览器使用该渲染结果与 `github-markdown-css`，检查修正前的英文浅色、中文深色桌面预览，并对十种语言逐一检查 390px 宽度。每份均加载 5/5 图片，无页面横向溢出，六章完整。这批浏览器证据仅证明排版初稿；后续 TR-1 修正快速开始第三步后，十份文档重新经过 GitHub Markdown API、本地路径及结构检查，没有重新截图，因此不能将截图作为最终步骤文案的证据。
- GitHub 会将自定义锚点 `quick-start` 转换为 `user-content-quick-start`。初次桌面检测仅查原始 ID，得到 false；随后按 GitHub 生成的 ID 检查，十种语言均存在目标。没有将初次检测误报为链接缺失。
- Logo 沿用原始 1024 × 1024 应用图标。截图输出为实际 PNG，1600 × 310；已目视确认只保留安全上部区域。分享封面 SVG 和 PNG 均为 1280 × 640，已目视确认 Logo、项目名称、定位及边距。
- GitHub 最新 Release API 返回 v1.15.1。官网与 GitHub Social preview 官方说明均返回 HTTP 200。未将旧 README 的 npm 徽章作为当前 npm 版本的证据。
- `git diff --check` 通过。工作区已有多处产品与记忆修改，本次没有覆盖它们。

## 项目事实依据

- `Seahorse.xcodeproj/project.pbxproj`：最低 macOS 15.2，当前营销版本 1.15.1。
- `CHANGELOG.md`：已发布的 Agent、多 Provider、封面、智能收藏、回收站、解析和更新等能力。
- `tasks/artifacts/release-codex-parsing-fix/evidence/local-release-verification.json`：v1.15.1 包架构 arm64；此处引用已有记录，未重新挂载安装包实测。
- `Seahorse/ContentView.swift` 的 `.onPasteCommand` → `PasteHandler`；`CopyMonitor.swift` 的权限、开关和双复制处理：窗口粘贴与全局采集入口。独立审查 TR-1 指出首次权限步骤顺序错误；复查 `AdvancedSettingsView.swift` 中无权限时禁用开关、`CopyMonitor.startMonitoring()` 中缺权限会关闭检测及权限更新只在开关打开时启动的逻辑后，十种语言均改为先授权，再返回高级设置确认复制检测开启。该修正只改文档，未实测首次安装。
- `AIManager.swift` → `AgentService.parseBookmark()`，以及 `AISettingsView.swift`：当前 macOS Provider、自动解析和设置入口。源码追踪不等于实际访问 Provider。
- `ExportImportManager.swift` 的全量导出与还原目录检查、`ImportService.swift` 的 HTML 导入：文档要求保留完整导出文件夹。
- 根 `package.json` 声明 `UNLICENSED`，GitHub license API 返回 404，文件清单未找到项目许可证；不擅自添加许可证或宣称授权。

## 未完成与验证边界

- GitHub Social preview **待配置**：本次仅交付本地封面，没有远程设置授权。
- 产品展示沿用既有真实截图，原截图版本未记录；尚无与当前交付版本绑定的新截图。因此不能宣称 README 指南的所有展示要求均已满足。
- GitHub Markdown API 渲染已验证；浏览器样式为本地近似 GitHub 样式，未推送变更，也未检查已发布仓库页面或新的 `og:image`。
- 未重新安装或构建应用，未执行单元测试或项目测试套件，未实测 AI、备份还原、iOS 或 Intel 兼容性。文档不声称本次已通过这些检查。
- Raycast 为工作区中已有的独立本地扩展，文档明确不承诺其包含于 v1.15.1 安装包；源码和用户既有文件保持不变。
- 翻译做了结构、关键事实与链接一致性检查，没有母语审校，不能视为语言专家认证。

## 证据入口

- [README 检查及内容哈希](../evidence/readme-checks.json)
- [桌面浏览器检测](../evidence/browser-checks.json)
- [十种语言窄屏检测](../evidence/mobile-checks.json)
- [英文浅色排版初稿预览](../evidence/en-light.png)
- [中文深色排版初稿预览](../evidence/zh-CN-dark.png)
- [素材及远程配置状态](../../../../docs/assets/README.md)
