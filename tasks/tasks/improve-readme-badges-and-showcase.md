# 完善 README 徽章、赞助入口与应用展示图

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 12:22) |
| Artifacts | [Artifacts](../artifacts/improve-readme-badges-and-showcase/) |
| Kind | Task |

## Scope

用户已确认：补齐Swift、MIT及真实工作流动态CI徽章，加入SSBun的GitHub Sponsors入口并核对可用性，以真实完整应用窗口和公开示例内容改善展示，十种语言同步并检查明暗/窄屏。沿用海马品牌，不改应用行为或用户资料，不提交、推送或发布。

## Plan

1. 准备真实发布版应用的隔离示例资料库与截图，核对图片来源和版本。
2. 同步十种README的徽章、GitHub Sponsors状态和新版展示素材。
3. 核对路径、真实徽章响应和页面呈现，记录GitHub Sponsors未开通等限制，完成必要审查。

## Execution Log

### 001 — 首屏事实和可用性

SWIFT_VERSION为5.0；MIT已存在。GitHub当前工作流为Build and Release及Pages部署；Build and Release最新v1.15.1运行cancelled，不能使用固定passing徽章。GitHub GraphQL返回SSBun hasSponsorsListing=false、sponsorsListing=null，赞助页面目前未开通；本次只准备入口和明确待开通状态，不代办资金账户或远程启用。现有dist保留v1.15.1发布应用，可用于有版本依据的真实截图。当前工作区已有后台记忆及任务文件修改，保持其原状。

### 002 — 新截图和首屏实现

已从dist的v1.15.1（build16）应用制作临时独立副本，仅修改bundle ID并本地ad hoc重签，以CFFIXED_USER_HOME隔离资料库和偏好，关闭复制检测；原用户应用进程保持运行。示例库为6条公开链接、2张项目已有示例图与1条笔记，六张书签封面为本次自制SVG，不伪称网站自动海报。拍摄1280×760点完整窗口，原始PNG2560×1520；以可编辑SVG背景和阴影排成1680×1120展示图，未改写UI。临时应用已退出。

十种README已同步新增Swift5、MIT、发布CI实时徽章和Sponsors待开通入口，替换版本可追溯的截图图注，添加支持说明。.github/FUNDING.yml目标为SSBun，徽章先链接本地支持说明，避免未开通账户的失效收款入口。四种新徽章实际返回HTTP200；Shields将当前最新已取消的发布运行显示为CI(release):failing，保留其真实结果。源码和既有社交分享封面未修改。

### 003 — 发布版来源与页面验证完成

本地v1.15.1 DMG摘要与GitHub Release资产API相同；只读挂载后，可执行文件与截图源应用完整字节一致，补齐了原展示图缺少版本追溯的问题。十份README的GFM渲染、路径和关键状态检查通过，均为7章、10个语言导航、9张图片；英文浅色和中文深色桌面预览已目视查看，十份390px窄屏均加载9/9图片、无横向溢出。Sponsors徽章检测器的初次空选择器误报已修正并重跑，实际状态入口正常显示待开通。

详细检查及限制见 [验证记录](../artifacts/improve-readme-badges-and-showcase/reports/verification.md)。未执行应用构建或测试套件；浏览器使用实际GFM服务端结果配本地样式，未推送或更改远程页面。

## Task Summary

**README 首屏与支持说明**：[英文](../../README.md)、[简体中文](../../README_ZH.md)及[翻译目录](../../docs/i18n/)同步新增Swift、MIT、发布CI实时徽章、Sponsors待开通入口和支持章节，并更新真实截图图注。

**GitHub Funding 配置**：[仓库配置](../../.github/)新增SSBun的Sponsors目标，保留账户尚未开通的明确说明。

**应用展示素材**：[素材目录](../../docs/assets/)替换狭长裁剪图，加入可追溯发布版的完整原始窗口和可编辑SVG排版，更新素材来源及维护说明。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 复用发布应用、现有海马品牌和示例图片，仅改文档/素材/Funding配置；没有新产品代码或依赖。 | 临时独立应用仅用于拍摄，已退出；无已知不必要实现。 |
| 稳定性 | A | 原用户应用保持运行，截图库与偏好隔离；新徽章返回200，十语GFM、链接及明暗/窄屏检查通过，见验证记录。 | 赞助账户未开通，CI服务当前显示failing且已披露；未构建/测试应用或母语审校，外部状态会变化。 |
| 完整性 | A | 已交付真实完整窗口、可编辑排版、全部徽章和十语支持入口；Funding目标SSBun且状态核对明确。 | 本地入口已准备但实际赞助须所有者开通；未提交或推送，符合本次边界。 |

## Target
- [x] T1: 十种语言 README 提供准确的编程语言、MIT许可证和真实CI状态徽章。
- [x] T2: README提供SSBun的GitHub Sponsors入口，并如实说明核对到的可用状态。
- [x] T3: README以更有吸引力且真实的应用展示图替换现有狭长裁剪截图，并核对各语言呈现。

## Result

- T1: 十份README新增Swift5、MIT及实际build.yml工作流动态徽章；四种新徽章返回200，CI当前服务标题failing如实保留，版本和触发范围已说明。 详情：tasks/artifacts/improve-readme-badges-and-showcase/reports/verification.md
- T2: FUNDING.yml配置SSBun，首屏Sponsors入口进入本地支持说明；GraphQL确认hasSponsorsListing=false，十份文档与徽章均明确未开通，不声称可收款。 详情：tasks/artifacts/improve-readme-badges-and-showcase/reports/verification.md
- T3: v1.15.1实际发布DMG与截图源应用校验一致，临时隔离库实拍2560×1520完整窗口，排版1680×1120 PNG与可编辑SVG；十语GFM及图片/路径检查、明暗桌面和390px窄屏检查通过。 详情：tasks/artifacts/improve-readme-badges-and-showcase/reports/verification.md
- Review gate: Passed — round-01独立只读审查无确认问题或Target阻断；主Agent复核原请求、赞助未开通的明确状态、截图来源和当前31文件快照均一致。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 十语新支持声明、实际账号限制及新合成展示图的来源与隐私边界需要独立核对。
- Snapshot: snapshot:tasks/artifacts/improve-readme-badges-and-showcase/evidence/b412d7a87167b7a3703c5aff29d5045393535688599a0c0ffc259747024c45b2.json#b412d7a87167b7a3703c5aff29d5045393535688599a0c0ffc259747024c45b2
- Evidence: 当前Result、Self Assessment及验证记录；已完成主Agent自检。
- Task fingerprint: f79d45f164f309934ab6da461dfcea236f076c32cea5e7d12c02d7781300d070

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/improve-readme-badges-and-showcase/reviews/round-01.md) | snapshot:tasks/artifacts/improve-readme-badges-and-showcase/evidence/b412d7a87167b7a3703c5aff29d5045393535688599a0c0ffc259747024c45b2.json#b412d7a87167b7a3703c5aff29d5045393535688599a0c0ffc259747024c45b2 | no blocking findings | 009dfc5d108cea313c53be06e36eee234e0a742a38e78949ec291578456a71d2 |

## Verification

- Passed: 最终31文件快照与独立审查报告一致；十语GFM、路径、9/9图片、明暗桌面与390px检查通过，git diff --check通过；无Swift/工程/工作流改动。Sponsors未开通和CI真实动态结果已披露；未构建或运行测试，未提交推送。
