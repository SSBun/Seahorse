# Review round 01

- Schema: task-review-report/v1
- Task: complete-localization-with-live-switching
- Round: 01
- Snapshot: snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/c02d0e867a49cec1ff3f0ad4292cefa28f70a6106ace5b34b2281d7835b8aff9.json#c02d0e867a49cec1ff3f0ad4292cefa28f70a6106ace5b34b2281d7835b8aff9
- Task fingerprint: 55c5c0e7f9379b851138e98592658687136d45ffd8042e03713a4668aa3b1adf
- Outcome: findings
- Mode: independent subagent
- Run: 1925ceb0-a011-462f-a2c6-283c0c41dfaa

## Reviewer feedback

## 审查模式与范围

本轮为独立、只读的 task-review。检查了原始请求、有效修订、T1–T3、任务基线差异、语言管理与本地化基础设施、Scene 入口，以及相关界面和服务调用方。随后检查作者验证材料。未修改文件、任务状态或运行环境。

指定快照为 `c02d0e867a49cec1ff3f0ad4292cefa28f70a6106ace5b34b2281d7835b8aff9`。主会话报告派发前机械校验通过；本轮工具不能计算哈希、读取 Git blob 或执行快照校验，无法独立确认全部内容身份。工作区整体差异仅作为补充观察，未将并行任务改动归入本任务。

## Findings

### TR-1 — P1：已打开的新增书签弹窗未随全局语言切换更新辅助功能文案

- **Location**：[ContentView.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/ContentView.swift:433)；[五语切换记录](/Users/caishilin/Desktop/personal/Seahorse/tasks/artifacts/complete-localization-with-live-switching/evidence/final05-matrix-results.json:722)。
- **Issue**：作者的最终运行记录直接显示，主窗口已切换语言，但既有新增书签弹窗的应用自有文案仍保留韩语。
- **Evidence**：英语、简体中文、繁体中文和日语的 `library` 快照中，`AXSheet` 标题及提交按钮始终为 `북마크 추가`，说明文字也始终为韩语；同时主窗口标题、侧栏及菜单已经切到对应语言。未保存的网址和标题确实保留。源码中该弹窗由 `.sheet` 创建，语言环境只在 Scene 根注入，没有在弹窗内部观察当前语言并更新环境的独立接线。
- **Impact**：至少辅助功能树中的弹窗文案没有即时更新，违反 T1 的辅助功能覆盖和 T2 的所有自有界面即时切换要求。当前材料不能支持“全部已打开面板均已更新”的结论。
- **Suggested next step**：为已呈现弹窗接通持续更新的语言环境，保留其状态与身份。重新验证同一个新增书签弹窗在五语切换中的标题、说明和按钮；同时检查其他共用呈现路径的弹窗。若认为是 AX 缓存问题，应补充可见画面与刷新后的 AX 对照，并修复辅助功能名称。

### TR-2 — P1：图片生成历史与详情仍直接显示英文风格、状态

- **Location**：[ImageGenerationPanelView.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Views/Management/ImageGenerationPanelView.swift:239)，同文件第 274、374 行；[ImageGenerationService.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Services/ImageGenerationService.swift:22)。
- **Issue**：风格选择卡片已接入翻译，但历史记录及详情中的相同术语仍走普通 `String` 输出。
- **Evidence**：
  - 历史行使用 `Text("\(task.style.title) · \(statusText(task.status))")`。`style.title` 返回 `Editorial` 等英文；`statusText` 返回 `Queued`、`Generating...`、`Completed`。
  - 资源中组合键 `%@ · %@` 在五语下均原样保留占位符，因此不会翻译插入的两个字符串。
  - 详情使用 `metadataRow("Style", task.style.title)`，其值通过 `Text(value)` 原样显示。
  - 资源已有 `Completed` 等译文，但这些调用没有查找它们。作者五语矩阵中的图片生成窗口始终是空记录页，未覆盖上述分支。
- **Impact**：非英语用户有生成记录时仍会看到英文风格和状态，详情风格也不随语言切换，违反 T1 和 T2。资源键完整、编译器提取覆盖完整不能排除此类动态参数遗漏。
- **Suggested next step**：在展示时按当前 locale 解析应用拥有的风格和固定状态，再组合输出；用户书签标题和后端原始消息继续原样保留。使用隔离的本地生成记录验证历史与详情，无需在线 AI 请求。

## Unverified risks

- **快照身份限制**：未独立完成哈希与 Git 身份校验。这是本轮工具限制，不是已发现的内容漂移；由主会话负责最终机械绑定。
- iOS 只有构建证据，没有即时切换 GUI 证据；在线 AI、真实导入导出、发布签名和公证未验证。以上属于已声明覆盖限制，本轮未单独认定为新增阻断项。
- TR-1、TR-2 已足以阻止当前 T1/T2 的完整性确认，需要修正并刷新受影响证据。

## Checks performed

检查了五种 `AppLanguage`、系统语言匹配与旧偏好回退、独立 `AILanguage`、偏好持久化、各 Scene 的 locale 注入、原生菜单更新边界、辅助窗口标题桥接、动态消息延后解析、用户字符串与翻译键区分，以及新增弹窗和图片生成记录的实际消费路径。没有发现根视图通过语言 `.id` 重建的实现。

## Author evidence examined

读取了任务 Result、资源审计结果及审计脚本、双平台构建成功摘要、最终五语矩阵脚本与结果、运行代码身份记录、资料语义比较结果、持久化与重开窗口记录、韩语菜单记录。

这些材料支持主要窗口、聊天草稿、书签输入和资料保留的部分结论；资源审计只验证键、语言集和参数格式，不能证明动态参数已本地化。五语矩阵自身包含 TR-1 的反证。

## Coverage limits

本轮未运行构建、测试、GUI 或在线请求；未逐条审校 795 个键的五语译文，也未逐一触发所有业务提示。构建与运行结论来自所读取的作者证据，源码路径和上述遗漏由本轮独立检查确认。