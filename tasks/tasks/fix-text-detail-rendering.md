# 修复文本详情页渲染与长行布局

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 15:24) |
| Artifacts | [Artifacts](../artifacts/fix-text-detail-rendering/) |
| Kind | Task |

## Target
- [x] T1: 修复截图所示文本详情页的长行换行、横向溢出及相关布局异常，使内容在合理窗口宽度内可完整阅读
- [x] T2: 保留文本原文、既有编辑保存及详情交互，按文本类型保持正确显示
- [x] T3: 构建通过，并对长文本、Markdown及窗口调整进行适当验证，明确未覆盖范围

## Scope

仅修复macOS文本详情及必要编辑器组件；保留原文、编辑保存和详情交互，不改变Markdown源码编辑模式。保留工作区其他翻译、Cloudflare等未提交改动，不运行测试套件，不提交、推送或发布。

## Plan

1. 复现长行布局，测量NSScrollView、NSTextView、文本容器与外层详情布局，定位根因。
2. 最小修正宽度约束与换行，复核共享组件在新增文本入口的行为。
3. 构建并隔离验证长文本、Markdown、窗口缩放、编辑保存及必要回归，记录限制；完成独立审查和最终校验。

## Execution Log

### 001 — 目标确认与调用链

用户已确认完整目标。实际详情入口为ItemDetailState → ItemDetailWindow → ItemDetailView的文本分支 → TextDetailContentView → MarkdownTextEditor。文本内容由详情局部State持有，修改后300ms防抖保存，消失时刷新。共享编辑器也用于AddTextView；MarkdownTextPreview没有当前调用。编辑器基于NSTextView.scrollableTextView()，未显式配置宽度跟随和水平伸缩；Highlightr替换属性文本并使用主题默认Courier14。暂未断言根因，待运行测量。窗口初始1600×1000并有autosave，截图中的超长行与右侧栏消失不能仅由窗口初始值解释。工作区有其他任务改动，本轮先保存两个相关源文件基线。

### 002 — 正式开窗复现

直接编译原MarkdownTextEditor与TextDetailContentView，在相似HSplitView中900／650／1200 pt宽度均正常换行，文档宽度随视口变化，排除“默认缺少换行配置”的简单假设。随后通过实际模块的ItemDetailState.showItem、ItemDetailWindow和完整ItemDetailView，用独立Bundle ID及隔离资料目录复现：默认窗口膨胀到24439 pt；要求900／650／1200 pt后仍恢复24439 pt，容器宽24073 pt；文本内容未变。实际用户进程只读窗口查询也显示详情窗口宽24213 pt。当前最小修正让手动布局的NSHostingView禁用内容驱动的窗口尺寸偏好，保留原生窗口与autoresizingMask拥有尺寸；完整构建和修正后运行待验。Markdown源码编辑与自动保存逻辑暂未改动。

### 003 — 约束根因与最小修正

禁用宿主sizingOptions与为编辑器实现sizeThatFits均未解决正式窗口的24439 pt膨胀，已完整撤回，两处均无最终差异。约束快照确认根内容视图fittingWidth24439，隐藏的NSTextField占位标题intrinsicWidth20773，水平抗压缩优先级750，且标题宽度不得超过内容宽度85%；SwiftUI宿主fittingWidth仅700，分栏最小宽601。仅在隔离进程把该标题水平抗压缩降至defaultLow后，同一窗口立即可缩到900／650／1200 pt，正文容器恢复534／284／834 pt并换行。最终源码只在ItemDetailWindow降低标题水平抗压缩优先级；实测500 pt还会压缩固定300 pt侧栏，因此同时把原生最小内容宽度设为分栏需求300+1+300=601 pt。final-03已验证标题修正后正常缩放；新增601 pt下限及编辑保存、关闭重开和其他类型切换待最终复跑。相关错误推断以本条为准。

### 004 — 验证隔离失误及撤回

早期实际模块探针只设置StoragePathManager.customPath，实际JSONStorage却通过StorageManager读取路径，导致7条本次生成的测试长文本写入本机旧默认目录。发现后停止探针并已向用户说明；精确记录7个UUID并核对内容签名，只从items.json和last-good.json移除这些条目。清理前在仓库外创建0700恢复备份，写入前检查无并发变化，回读确认30条减为23条，其余条目及恢复快照其他字段清理前后语义一致。没有验证开始前的旧目录完整快照，不声称早期整个过程与初始字节完全相同。未将23条旧资料存入仓库或发给Reviewer。见probe-fixture-cleanup.json。

### 005 — 最终构建与真实链路复验

最终build-macos-04完整Debug构建通过。修正探针在DataStorage初始化前，用独立Bundle ID的安全作用域书签选定临时目录，并核验目录设备号与inode一致；路径别名检查的早期失败均在初始化前停止。最终实际ItemDetailState、窗口、完整ItemDetailView、编辑器及JSONStorage未替换，全部操作在临时目录内，旧默认目录清理后的两文件哈希在复跑后保持不变。

601／650／900／1200 pt正文容器随宽度调整，长段落、中英混排及长连续URL代码换行，原文一致，侧栏始终在窗内；AX要求500 pt后独立读回601 pt且已看最小宽度截图。9项实际交互全部通过：防抖编辑保存、短文本、超长书签标题、图片、切回保留编辑、深浅外观保留内容、关闭前保存及重开。临时JSON文件核对最终关闭前编辑已落盘。已目视核对深色900、浅色900和最小窗口截图，verify-evidence与源码空白检查通过。未运行测试套件、未重启用户主实例，其他边界见verification.md。当前交付代码仅ItemDetailWindow一文件，不含撤回的宿主或编辑器改动。

## Task Summary

**详情窗口**：[预览视图](../../Seahorse/Views/Previews) 降低隐藏占位标题的水平抗压缩优先级，沿用尾部截断，避免长标题撑宽窗口；最小内容宽度设为分栏所需601 pt。未改编辑器、存储、延迟挂载或双击动作。

**验证与恢复材料**：[任务证据](../artifacts/fix-text-detail-rendering/evidence) 保存正式开窗基线、约束干预、最终构建与实际布局／交互／落盘检查、深浅与最小宽度截图，以及验证条目误写的精确撤回和后续隔离核验。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 最终只修改一处标题布局优先级及原生最小宽度，编辑器和宿主尝试已撤回，无新增生产抽象或依赖。见任务源码差异。 | 未优化窗口其他无关行为。 |
| 稳定性 | A | 实际窗口四种宽度、九项交互、隔离JSON落盘通过；误写验证条目已精确撤回，清理后旧目录哈希未再改变。 | 没有误写前旧目录完整快照，不作逐字节原状保证；未实测全部显示器、IME和真实双击时序。 |
| 完整性 | A | 截图场景在正式开窗链路复现并修正；长文本、Markdown、缩放和保存／重开已验证，深浅截图已查。 | 用户主实例未重启，使用实际新构建模块的独立应用验证；无iOS或测试套件。 |

## Result

- T1: 正式开窗基线24439 pt；降低占位标题水平抗压缩优先级后，最终实际模块在601/650/900/1200 pt保持指定宽度，正文自动换行且侧栏在窗口内；AX要求500 pt独立读回601，深浅与最小宽度截图已查。见layout-window-before、layout-actual、minimum-window-readback及截图。
- T2: 生产修改仅ItemDetailWindow布局优先级与最小宽度，编辑器／保存／双击／挂载未改；四种宽度原文一致，九项实际交互通过，关闭前编辑已在隔离JSON落盘。误写旧目录7条测试记录精确撤回，清理前后其余23条及恢复其他字段一致，后续隔离运行旧文件哈希不变；没有误写前完整字节快照。
- T3: 最终build-macos-04完整Debug构建成功；verify-evidence零错误，实际源码空白检查通过。独立AppKit应用链接实际完整模块，使用正式详情链路和经目录身份核验的临时JSONStorage，长文本／Markdown／缩放／保存重开通过。未重启用户主实例，未运行测试套件、iOS、全部显示器／IME／真实双击时序；详见verification.md。
- Review gate: Passed — round-01独立只读审查Findings none，未见新增目标阻断缺口。父会话核对单一源文件差异、四宽度／9项交互及隔离事件撤回边界，审查后check-evidence verified；保留主实例未重启、未测场景和无误写前完整快照限制。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 共享原生详情窗口的布局约束影响文本、书签和图片；需要独立核对最小宽度、占位标题根因、保存和挂载保留，以及验证隔离失误的撤回边界。
- Snapshot: snapshot:tasks/artifacts/fix-text-detail-rendering/evidence/17e7b65ad3377d44a1fab8f652fff2e8fb16ec3c8bed793faed9225c3c0504ba.json#17e7b65ad3377d44a1fab8f652fff2e8fb16ec3c8bed793faed9225c3c0504ba
- Evidence: 当前Result、自评、verification.md及布局基线／干预／最终矩阵、9项真实交互、隔离目录与旧目录撤回核验、深浅和最小窗口截图、final-04构建。
- Task fingerprint: 84f64180b0e1cf71232228524d09fe4aeba0f29d0a49d42c8c39dfc1c5afbc5d

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/fix-text-detail-rendering/reviews/round-01.md) | snapshot:tasks/artifacts/fix-text-detail-rendering/evidence/17e7b65ad3377d44a1fab8f652fff2e8fb16ec3c8bed793faed9225c3c0504ba.json#17e7b65ad3377d44a1fab8f652fff2e8fb16ec3c8bed793faed9225c3c0504ba | no blocking findings | f405b34f737df075b20bc3ac0a08bb6628437c85d80b952dac755e3483492349 |

## Verification

- Passed: 独立round-01无确认问题；终态前51文件快照及审查报告check-evidence verified，源文件与实际Debug模块SHA-256逐项回读一致，当前源码空白检查通过；四宽度、9项交互、601下限、隔离落盘和撤回摘要回读通过，自评及限制不变。用户主实例未重启，测试探针已停止，无测试套件、提交推送发布。
