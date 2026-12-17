# 按 README 指南重构项目文档入口

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-01 20:37) |
| Artifacts | [Artifacts](../artifacts/refactor-readme-with-guide/) |
| Kind | Task |

## Scope

重构根目录 README 与品牌展示素材，沿用 README_ZH.md 作为简体中文权威入口；用户已确认十种语言交付，作为本次多语言文档的明确语言例外。保持应用、网站和既有品牌不变，不发布、不修改远程仓库设置，不覆盖工作区既有产品改动。

## Plan

1. 核对发布版与当前工作区事实，形成一致的安装、使用和限制说明。
2. 沿用海马图标，准备经过隐私检查的截图及可编辑分享封面，同步十种语言。
3. 检查路径、外部入口与实际呈现，记录限制并按实际风险完成审查及交付。

## Execution Log

### 001 — 范围确认与事实核对

用户已确认文档及展示素材范围与十种语言交付。工程最低系统为 macOS 15.2，GitHub 最新 Release 为 v1.15.1；旧中文 README 的 macOS 13 要求过时。根 package.json 声明 UNLICENSED，GitHub license API 返回 404，因此不宣称开源许可证。工作区有多个既有产品改动，保持不动。既有 snapshot.png 实际为 JPEG，其中一张卡片含内部文件名；计划只复用上部安全区域，并明确历史截图的版本限制。

### 002 — 文档与素材交付及自检

十种语言 README 已完整重组，保留原简体中文路径，其余八种新增于 docs/i18n。新增复用 Logo、安全裁剪截图、1280 × 640 SVG/PNG 分享封面及素材说明。十份文档均经过 GitHub Markdown API 渲染、本地链接检查和 390px 浏览器检查；英文浅色与中文深色桌面预览已目视检查，图片均加载，无横向溢出。初次锚点检测未考虑 GitHub 的 user-content 前缀，后续已据实际 DOM 核对。

Social preview 未配置；既有截图版本未记录，不能宣称满足完整 SOP 的当前版本截图要求。没有重新构建、安装或测试应用。详细证据见 [验证记录](../artifacts/refactor-readme-with-guide/reports/verification.md)。

### 003 — TR-1 权限顺序修正

独立审查发现文档先启用复制检测、后授权的顺序与首次无权限流程不符。主 Agent 复查高级设置禁用条件及 CopyMonitor 缺权限关闭开关的分支后，十种语言均改为先授予辅助功能权限，再返回高级设置确认检测已开启。十份文档已重新通过 GFM API、结构和路径检查。浏览器截图保留为排版初稿证据，验证报告已明确其早于本次步骤修正，未将其作为最终文案证据。

## Task Summary

**README 入口**：[英文](../../README.md)与[简体中文](../../README_ZH.md)统一定位、下载、上手、功能、数据流、版本限制及许可证事实。

**多语言文档**：[翻译目录](../../docs/i18n/)新增其余八种语言的完整 README，统一十种语言导航及相对路径。

**品牌与展示素材**：[素材目录](../../docs/assets/)复用原 Logo，加入安全裁剪截图、可编辑分享封面及 PNG，并记录来源与待配置状态。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 沿用既有品牌、中文入口与构建方式，仅变更文档和展示素材；无新依赖或产品抽象。 | 没有已知实质冗余；十种语言为已确认交付要求。 |
| 稳定性 | A | 六章、五组功能、十个导航一致；最终文档本地链接与GFM渲染通过，排版初稿图片及窄屏检查通过；TR-1权限顺序已按源码修正，见验证记录。 | 没有重新安装或构建；最终第三步修正后未重拍截图；翻译未做母语审校，外部服务可变化。 |
| 完整性 | A | 已交付十份文档、Logo、真实历史截图和两种格式封面；无法完成项已明确记录，符合 Target 的披露要求。 | Social preview 待配置，截图缺少版本追溯，不能声称全套 SOP 已完全达标。 |

## Target
- [x] T1: README 按指南重组，项目定位、安装、功能、限制和导航与可核实事实一致。
- [x] T2: 品牌素材、真实产品展示及十种语言文档按指南交付，无法完成项明确说明。
- [x] T3: 文档链接与呈现经过检查，保持应用行为和现有品牌不变。

## Result

- T2: 十种完整语言、原 Logo、安全裁剪历史截图和1280×640 SVG/PNG已交付；Social preview待配置及截图版本不可追溯已明确披露。 证据：tasks/artifacts/refactor-readme-with-guide/reports/verification.md
- T1: 十语项目事实与源码核对；TR-1已修正为先辅助功能授权、再返回高级设置确认开关开启。最终GitHub Markdown API及路径结构检查通过。证据：tasks/artifacts/refactor-readme-with-guide/reports/verification.md
- T3: 最终十份路径、结构、GFM渲染与git diff --check通过。浏览器390px及明暗截图为修正步骤前的排版证据，局限已披露。无应用行为或品牌变化；未构建或运行测试。证据：tasks/artifacts/refactor-readme-with-guide/reports/verification.md
- Review gate: Passed — round-02 独立只读审查未发现问题，TR-1 resolved；主Agent复核十语步骤与源码一致，报告和当前快照机械核对通过。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 十种完整翻译与发布边界广泛重写；修正TR-1后需独立复核。
- Snapshot: snapshot:tasks/artifacts/refactor-readme-with-guide/evidence/846e3d85205eaaed563dd2f03ec05732abb4d6cd97d6db7aa6f074f7897aaed2.json#846e3d85205eaaed563dd2f03ec05732abb4d6cd97d6db7aa6f074f7897aaed2
- Evidence: tasks/artifacts/refactor-readme-with-guide/reports/verification.md；当前Result与Self Assessment
- Task fingerprint: e3f2189086e2d1d8d69e693771b827666f75862e3986e4570dbc75d712aaa8af
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/refactor-readme-with-guide/reviews/round-01.md) | snapshot:tasks/artifacts/refactor-readme-with-guide/evidence/99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb.json#99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb | findings | 2a90578f065e372e5e35ceeea7a244aa3872c3f79d0c892a586f66881caff581 |
| 02 | [Round 02](../artifacts/refactor-readme-with-guide/reviews/round-02.md) | snapshot:tasks/artifacts/refactor-readme-with-guide/evidence/846e3d85205eaaed563dd2f03ec05732abb4d6cd97d6db7aa6f074f7897aaed2.json#846e3d85205eaaed563dd2f03ec05732abb4d6cd97d6db7aa6f074f7897aaed2 | no blocking findings | 7aeeb6502dcb29e0b1f2876985116a21701d99c0155c76cd98ead53ad3869c4f |

## Verification

- Passed: 最终21文件快照与两轮审查报告检查通过，git diff --check通过，TR-1十语修正已独立复核；最终GFM及路径结构检查有效，浏览器证据仅用于排版初稿。未构建或测试应用；历史截图版本与Social preview待配置限制已披露。
