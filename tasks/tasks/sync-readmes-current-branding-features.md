# 同步全部 README 的当前图标与功能

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-09 11:25) |
| Artifacts | [Artifacts](../artifacts/sync-readmes-current-branding-features/) |
| Kind | Task |

## Target
- [x] T1: 所有受维护README与当前项目图标和已实现功能一致，现有多语言版本完整同步，不将规划或未发布能力写为已发布
- [x] T2: 各README的导航、图标图片、文档、下载和使用入口准确，保留各自用途与语言；其他代码和历史报告保持

## Scope

用户确认12份受维护README：根目录英文/简中、docs/i18n八种语言，以及Raycast和素材目录说明。现有语言与路径保持，只改这些README与必要的文档logo/分享封面；不改应用、扩展运行资源、历史报告或远程设置，不提交/推送，不运行测试套件。

## Plan

1. 核对当前源码、发布API和图标，保存基线及证据；沿调用路径确认待新增的功能描述。
2. 同步十种主README：当前图标、近期源码能力、五语UI、工具菜单、手动网页验证、HTML导出与Agent/MCP区别；修正设置导航及版本核对日期。
3. 同步Raycast和素材README，替换文档logo与封面中的内嵌图标，保留用户原始展示图。明确新封面未上传远程。
4. 校验十二份文档的语义对齐、路径、导航、图片与来源，检查本地渲染和已知远程入口；记录限制并按实际风险完成验收。

## Decisions

应用最低版本以工程15.2为准，UI语言是五种而非README的十种。最新公开发布API仍为v1.15.1，近期能力放在明确标识的当前源码章节。内置Agent只读，但外部MCP有写入/删除工具；HTML导出含书签备注并在线加载Google站点图标。保留安装/数据限制，不将文档检查写成运行验证。既有library.png保留原字节，图注承认较早界面与工具栏差异。

## Execution Log

### 001 — 范围确认与事实核查

用户确认目标。已读取12份README、当前图标及相关源码，保存15文件基线。文档logo仍为旧图，工程图标已更换；源码支持网页手动验证、Tools菜单及可搜索HTML导出，当前文档漏写。关于页实际提供更新入口，旧文档却写在Advanced；素材说明还残留Swift5。GitHub公开API确认latest仍为v1.15.1，当前公开分享图URL仍为旧托管地址。完整边界和入口链保存在feature-facts.md。

### 002 — 同步与验收

十种主README已同步6项当前源码能力、正确设置导航、五语UI说明和发布状态，并更新核对日期。Raycast说明补齐多词搜索、只读/刷新/目录与网络边界；素材说明纠正Swift5旧内容并记录当前本地图与远程旧封面的差异。文档logo直接复用当前应用图标，封面SVG只替换内嵌图标并导出PNG；原始library图和历史素材保留。

12份README的路径/导航/图片/构建命令和内容结构检查通过，13个去重外部入口HTTP200。marked本地GFM预览逐份在浏览器加载无缺图/横向溢出，已看英/中浅色、中深色和封面截图；浏览器空间已关闭，未升级。148个受保护代码/配置文件散列不变。未运行应用、构建、测试、真实服务或安装命令，未提交、推送或改远程设置。当前MCP界面旧提示与实际删除工具不一致，已记录，不超范围改应用文案。完整证据与边界见evidence/verification.md。

## Task Summary

**多语言README**：[项目文档](../../) 同步10种既有语言的当前图标与6项源码能力，修正设置职责、核对日期和截图版本边界，保留原导航、安装代码及发布限制。

**Raycast文档**：[Raycast](../../raycast-extension) 复用当前文档logo，说明多词搜索、仅书签/只读、本地存储与手动刷新、网络图标及独立安装状态。

**品牌素材与维护说明**：[素材](../../docs/assets) 同步logo和分享封面的应用图标，记录新图尚未上传远程，保留原始展示图与历史排版源。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | A | 复用现有12份文档、语言导航和品牌素材，只补当前源码章节与修正过时说明，无新增语言目录或产品依赖。 | 主文档保留概览及近期变化两层，部分主题重叠用于区分版本。 |
| 稳定性 | A | 来源沿实际调用链核对；全部本地路径/锚点、13外链、12文档浏览器加载和148代码散列检查通过。 | 本地GFM不是GitHub上线后呈现；未重新安装应用/执行实际功能，也无外部母语审校。 |
| 完整性 | A | 12份README和必要本地品牌图已同步，十语新增主题一致，当前源码/发布/截图/远程封面状态均明确。 | 新封面未上传GitHub、产品截图保留旧图说明，均在本次授权边界内；未改应用中相关MCP旧提示。 |

## Result

- T1: 12份README已更新，10种主语言同步6项当前源码能力、五语UI与设置导航、当前图标及发布边界；文档logo/封面图标与当前AppIcon字节相同。来源链和限制见feature-facts.md/verification.md，未将新能力写成v1.15.1已发布。
- T2: 12份本地路径、锚点、导航、图片及主文档构建命令检查通过，13个去重外链HTTP200，浏览器逐份无缺图/横向溢出并检查英中浅色/中文深色。保留library原字节，148代码/config散列不变；本地封面已更新，远程未上传且明确说明。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 既有文档和品牌素材的有界事实同步；不改运行逻辑、安装命令、权限或远程配置，各新增事实已沿当前入口链核实。
- Snapshot: snapshot:tasks/artifacts/sync-readmes-current-branding-features/evidence/775feabfc08804b60614043e7a1c58babddbc324221ecf49571876620092bcb7.json#775feabfc08804b60614043e7a1c58babddbc324221ecf49571876620092bcb7
- Evidence: evidence/verification.md、feature-facts.md、verification.json、browser-checks.json、external-link-results.json、asset-hashes.json及deliverable-identities.json；当前Self Assessment已记录范围与限制。
- Result clarity: 用户确认所有12份受维护README及必要本地素材，保留现有语言与品牌；实际15交付文件覆盖该范围，发布/当前源码/旧截图/远程封面状态明确。
- Bounded impact: 仅12份README和3份本地文档素材变化；主语言导航、构建命令、原展示图保持，148个Swift/TS/项目配置文件散列不变，无产品运行影响。
- Low risk: 文档可逆，无依赖安装、脚本执行、数据变更、发布或账号设置修改；新增网页验证、HTML隐私与MCP写删说明以实际消费链为准，不放宽原有边界或承诺未核实能力。
- Sufficient verification: 当前源码/项目/CI与latest公开API核对，12文档本地GFM浏览器加载和路径、13外链、图标一致/封面尺寸与原图散列全部通过；十语新增内容按同一事实表人工对照。未重装应用、执行真实功能、母语外审或核对发布后的GitHub呈现，限制已明确。
- Task fingerprint: 8b0d428bcae7b4cf8d6a7f18fea661524e59bf526d9027f3f07272a3e79ea1e2

## Verification

- Passed: 冻结69文件快照与当前15交付文件散列一致；148代码散列再次确认未变，所有目标有当前证据，Scorecard与最终观察一致。浏览器已关闭，未运行构建/测试或安装命令，未提交/推送/改远程；新Social preview待上传、旧应用MCP提示未改均为已披露范围外事项。
