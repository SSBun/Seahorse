# Review round 02

- Schema: task-review-report/v1
- Task: complete-localization-with-live-switching
- Round: 02
- Snapshot: snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/50bffd4857ec8afa7543c1503a84701ff7cfcd6bdd1b9c5e4e151ed528113ac4.json#50bffd4857ec8afa7543c1503a84701ff7cfcd6bdd1b9c5e4e151ed528113ac4
- Task fingerprint: eb25e92f0e030dee0baaeb603eb3348ef382f451b847bc1aaf2be3a8cf6ef8a6
- Outcome: findings
- Mode: independent subagent
- Run: 83d1aaac-d797-4985-adfc-7e2b5f67319a

## Reviewer feedback

## 审查模式、范围与快照

本轮为 fresh independent subagent 的只读 task-review，反馈对象为主会话。已先检查原始请求、有效约束、T1–T3、任务基线差异和关键源码，再检查作者详细证据。未修改文件或状态，未运行 shell、构建、测试、GUI 或在线请求。

指定快照：`50bffd4857ec8afa7543c1503a84701ff7cfcd6bdd1b9c5e4e151ed528113ac4`。读取了 manifest 的部分内容；工具不能计算 SHA-256、读取 Git blob 或执行 `check-evidence`，因此没有独立完成机械身份校验。主会话报告的校验结果不等于本 Reviewer 已完成校验。整体工作区差异仅作补充，没有将并行设置、聊天或 Swift 6 工作归入任务基线。

## Findings

### TR-3 — P1：生成失败记录保存已翻译的错误，之后切换语言无法更新

- **Location**：[AIManager.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Services/AIManager.swift:30)、[ImageGenerationService.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Services/ImageGenerationService.swift:283)、[ImageGenerationPanelView.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Views/Management/ImageGenerationPanelView.swift:280)。
- **Issue**：本轮将 `AIError.errorDescription` 改为立即本地化，但未改动生成服务将 `error.localizedDescription` 固化为 `.failed(String)` 的路径。历史显示再将这个已翻译的完整字符串当成资源键查找，无法恢复原始键及参数。
- **Evidence**：
  - “Generate Cover” 按钮直接调用 `service.generate`，没有必须已配置服务商的前置限制。
  - `getImageSettings()` 在没有图片服务商时抛出 `AIError.missingProvider`。
  - 当前 `errorDescription` 在简体中文下返回 `请在“设置 > AI”中添加或选择服务商。`。
  - 服务捕获后将该中文保存进任务状态并落盘。切至英语后，`Localization.string(message, locale: locale)` 查找的是中文全文；资源的键是英文 `Add or select a provider in Settings > AI.`，中文只存在于译文值中，因此回退保留中文。
  - 含参数的 `AIError.apiError` 也会丢失模板身份，不能通过完整字符串查找修复。
- **Impact**：实际生成失败后的应用自有错误提示会保留失败时语言，且重启后仍保留，违反 T1/T2。这是本轮即时本地化与原有持久化消费路径之间的具体缺口；原始后端消息应保留的边界不涵盖应用拥有的提示及包装。
- **Suggested next step**：为应用拥有的生成错误保存稳定键或错误标识及参数，显示时解析；原始后端内容独立保留，并兼容既有记录。至少用“缺少图片服务商”这一无需网络的真实失败路径验证五语切换及重开后的显示。现有 fixture 的英文中断键和原始后端文本没有覆盖此路径。

### TR-4 — P2：图片详情的文件大小单位仍保留启动语言

- **Location**：[ImageGenerationPanelView.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Views/Management/ImageGenerationPanelView.swift:374)；[详情矩阵结果](/Users/caishilin/Desktop/personal/Seahorse/tasks/artifacts/complete-localization-with-live-switching/evidence/remediation/remediation-final-detail-matrix-results.json:759)。
- **Issue**：详情日期已显式使用当前界面 locale，但文件大小仍通过不接收当前 locale 的 `ByteCountFormatter.string` 生成普通字符串。
- **Evidence**：作者同一详情窗口的日语快照显示日语标签、风格及日期，文件大小却为 `296바이트`；韩语快照也为相同值。该值由应用主动格式化后交给 `metadataRow` 显示，不是系统拥有的对话框。
- **Impact**：详情面板存在可观察的混合语言，T1/T2 的完整覆盖结论需要收窄或补齐。
- **Suggested next step**：使用能够指定当前界面 locale 的字节计数格式化方式，并复查同一已打开详情在五语下的单位。无需改动存储的字节数。

## Previous findings

- **TR-1：resolved。** 新修饰器直接观察 `LanguageManager.shared`，只更新 locale，没有通过 `.id(language)` 重建内容。源码搜索确认全部 19 个 sheet/popover 入口均已接入。作者当前矩阵显示同一进程及窗口中的既有新增书签弹窗标题、说明、按钮随五语变化，未保存网址及标题保持不变。
- **TR-2：resolved（原问题范围）。** 历史风格、Queued/Generating/Completed 固定状态及详情风格均在显示时查找。当前有内容矩阵支持八种风格、完成状态、固定中断原因及详情风格/日期更新，用户标题保持原样。TR-3 是相邻错误生产与持久化路径的新缺口；不将其记为原修正无进展。

## Unverified risks

- **T1/T2，阻断完整目标确认**：TR-3 是源码可确定的失败路径遗漏；需要修正并刷新对应证据。
- **T1/T2，报告项**：TR-4 已有运行证据，应纳入覆盖说明及修正。
- **T3，当前不单独阻断**：iOS 没有 GUI 验证；排队、生成中仅作静态检查；在线 AI、真实导入导出、生产签名和公证未验证。这些限制没有被本轮认定为功能损坏。
- **快照身份**：无法独立机械绑定，需由主会话继续承担最终校验。本轮未确认具体内容漂移。

## Checks performed

检查了完整任务 patch 的分段内容、五语言模型、语言选择持久化、Scene locale 注入、原生菜单与标题桥接、延后解析消息、全部呈现入口接线，以及生成历史、详情、错误生产、落盘和重新加载路径。检查了相关用户字符串与应用翻译键的消费区别。资源直接抽查包括服务商缺失、API 错误模板及中断原因。

## Author evidence examined

读取了原始请求、首轮审查报告、当前任务 Result、自评与审查账本，以及 remediation 中的资源审计、19 入口审计、双平台构建摘要、运行代码身份记录、五份资料语义比较、五语矩阵脚本和结果、详情矩阵的运行记录及日语/韩语结果。

这些材料支持两个既有 finding 的修正，并直接暴露 TR-4；构建成功、资源键完整与 fixture 成功不能排除 TR-3 的错误捕获路径。

## Coverage limits

没有逐条母语审校全部 797 个资源键，没有逐一触发所有业务提示。未独立运行构建、测试或应用，也未核验截图的全部视觉细节。构建与运行结论来自已读取的作者材料；TR-3 来自当前源码的输入到持久化再到显示的完整静态链路，TR-4 同时有源码与当前运行记录支持。本轮不授予批准或完成授权。