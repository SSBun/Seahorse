# 补全应用多语言并支持全局即时切换

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-03 17:59) |
| Artifacts | [Artifacts](../artifacts/complete-localization-with-live-switching/) |
| Kind | Task |

## Target
- [x] T1: Seahorse 应用仅提供英语、简体中文、繁体中文、日语和韩语五种界面语言，所有自有面板及关联界面文案翻译完整，包括近期新增页面与聊天面板
- [x] T2: 切换界面语言后所有自有窗口与界面即时更新且无需重启，选择持久化并保留当前用户状态
- [x] T3: 构建通过，五语翻译覆盖、格式占位符、长文案和主要面板及多窗口即时切换完成适当验证

## Scope

用户将界面语言范围明确调整为英语、简体中文、繁体中文、日语和韩语。补齐全部应用自有面板、菜单、提示与辅助功能文案；保留无需重启的全局切换要求。用户收藏内容、AI 输出语言设置和 README 独立保留，系统拥有的对话框文案由 macOS 控制。不提交、推送或发布，不运行单元测试或项目测试套件。

## Plan

1. 补齐五语资源与动态文案入口，完成原生菜单和各窗口的即时切换接线。
2. 检查翻译覆盖与格式参数，构建并验证主要面板、多窗口切换和输入状态保留。
3. 自检实际结果，完成独立只读审查与最终验证。

## Execution Log

### 001 — 即时语言更新接线

已将界面语言收敛为五种，保留独立的 AI 输出语言选项；所有 SwiftUI scene 注入语言环境，原生菜单和聊天输入辅助功能接入当前语言查找。L10n 保留本地化键，删除语言切换要求重启的提示。默认分类仅在展示层翻译，数据中的名称及过滤规则不变。已修正一批动态标签和辅助方法的本地化入口；当前 Debug 构建通过，但五语资源、覆盖扫描和实际界面验证尚未完成。工作区存在其他任务改动，使用任务开始时的临时源文件快照区分本轮修改。

### 002 — 五语资源与首次界面检查

已生成五语资源，共 784 个文案键，缺失、空值和格式参数不一致检查均为零；Debug 构建通过。隔离运行使用独立 Bundle ID、资料目录和三条人工示例书签，避免改动真实资料库。实际切换到日语后，设置、侧栏、卡片标签和顶部菜单更新，语言菜单仅有五项；主窗口标题仍显示旧英文，必须修正原生标题更新。菜单中的帮助项也需补核更新时机。全部窗口状态保留和完整逐页检查尚未完成。

### 003 — 原生标题与已显示提示的更新

主窗口导航标题改为按语言环境显式解析，原生菜单补充新增和修改项的监听，并避免相同标题重复写入。错误提示保留原始模板或错误对象，显示时解析当前语言；已接入设置、添加与详情、导入导出、备份及 Toast，避免提示缓存旧语言。并行会话已完成分类与标签界面重排，本任务保留其布局，仅适配编辑弹窗的文案接口，并区分该部分基线。当前资源为 794 键，五语缺失、空值及格式参数检查均通过；最新 macOS 和 iOS Simulator Debug 构建通过。最终 GUI 与状态保留验证尚待完成，未运行单元测试或项目测试套件。

### 004 — 五语多窗口和输入保留对照

在 final-macos-02 构建的隔离副本中完成五语切换：同一进程内主窗口、设置、详情、聊天和图片生成的窗口 ID 均不变，正文与标题即时更新；聊天消息、混合文字草稿及新增书签面板未保存的网址和标题在五次切换中保持不变。已检查日语、韩语设置截图，长文案与顶部标签可见。辅助窗口标题通过原生桥接同步，不重建内容。验证副本改用本地 ad hoc 签名并通过完整性检查，LaunchServices 启动且确认隔离环境；这不证明分发签名或公证。自检进一步收窄原生菜单处理范围，避免翻译自定义分类等用户子菜单；该最后修正的构建与复跑、重启持久化及独立审查尚待完成。

### 005 — 最终构建、资源审计与状态保留验证

已完成菜单边界修正及生成记录、服务商、AI 解析等术语校对。最终资源 795 键，五语缺失、空值、位置参数类型映射及翻译标记检查均为零；当前 macOS 与 iOS 编译器提取的 439 个键均有资源。macOS final-macos-06 与 iOS Simulator final-ios-04 构建通过。最终代码的五语多窗口对照保留同一窗口 ID、实际书签详情、聊天记录和草稿、新增面板两处未保存输入；切换前后四份资料 JSON 的语义完全一致，包含修改时间。已验证退出后保留韩语设置并在重开后的各窗口显示韩语，检查五个设置页面及日语、韩语长文案截图；AI 输出语言仍独立显示 English。GUI 使用 final-macos-05，其 debug dylib 与最终构建逐字节一致，最后增加的 pt 资源值与此前显示回退值相同。已将原始请求、差异、构建摘要、资源审计、截图和切换矩阵保存为任务证据。未运行测试套件、在线 AI、真实导入导出或 iOS 运行验证；分发签名及公证不在本轮范围。独立只读审查尚待完成。

### 006 — 首轮独立审查确认两处遗漏

独立只读审查确认 TR-1：原五语矩阵实际保留了新增书签弹窗的韩语文案，先前“全部正文即时更新”的表述过强；输入保留证据仍有效，弹窗语言结论由本条纠正。TR-2：图片生成空历史未覆盖历史风格及固定状态、详情风格的普通 String 输出。已保存首轮报告，并返回修正阶段。现在为全部 19 个 sheet/popover 呈现入口增加直接观察语言的稳定修饰器；图片历史、详情与本地失败原因改为显示时查找，生成日期跟随界面 locale。当前新增资源共 797 键；修正后的最终构建及有内容的界面复跑尚待完成。

### 007 — 首轮问题修正后的有内容验证

已在最终修正构建验证 TR-1：同一新增书签弹窗连续切换五语，标题、说明、提交与取消按钮的 AX 文案均与当前资源匹配，日语实拍同步更新，网址和标题草稿保留。静态呈现审计确认 19 个 sheet/popover 入口接入同一稳定语言修饰器。TR-2 使用隔离资料库的 8 种风格完成记录及 2 条失败记录验证；五语历史的全部风格、完成状态、本地失败原因已更新，原始后端消息和用户标题保留；同一已打开图片详情的风格与日期格式也完成五语对照。五份资料 JSON 在切换前后语义一致。顺带修正风格、清除完成记录及韩语欢迎语的直译。资源现为 797 键，参数审计通过，macOS 与 iOS Simulator 最终构建通过；排队和生成中状态仅按实际固定键查找路径静态核对，没有发起在线生成。新的独立只读复查尚待完成。

### 008 — 第二轮审查与错误持久化修正

第二轮确认 TR-1/TR-2 已解决，同时发现 TR-3：生成服务把已翻译的 AIError 全文固化落盘，切换语言后无法恢复模板；TR-4：图片详情的字节单位仍使用启动语言。已保存第二轮报告并返回修正。现以可编码的稳定错误代码及原始参数保存应用错误，保留旧 failed 字符串以便旧版本读取，加载时按已知完整模板恢复旧错误而不改原始字段；未知后端消息保持原样。图片详情和普通图片详情改为缓存字节数、显示时按当前 locale 格式化，也补齐 iOS 详情日期的 locale。当前资源 799 键，构建及真实无服务商失败路径、重开后显示和单位验证尚待完成。

### 009 — 真实失败、旧记录及重开验证

在简体中文界面通过实际书签详情“不使用参考图”进入生成，核对隔离配置 ai_agent_providers 为空后点击生成，真实 getImageSettings 路径在网络请求前抛出 missingProvider。落盘保留 failed 英文兼容串及 failure.code=missingProvider；同一失败记录五语切换、正常退出重开后的再次五语切换均更新文案。另验证旧格式中文无参数错误、日文带参数 API 错误和新格式 API 错误：只翻译应用模板，原始参数保持不变，旧字段继续可读。五份资料 JSON 在切换前后语义不变。文件大小同窗实测为英语 296 bytes、简中 296字节、繁中 296 byte（Foundation 当前 locale 格式）、日语 296バイト、韩语 296바이트；生成日期及用户元数据仍正确。普通图片详情也改为缓存原始字节数后显示时格式化，iOS 日期仅构建核验。799 键格式审计及最终 macOS/iOS Simulator 构建通过；未运行测试套件或在线 AI。第三轮独立复查尚待完成。

## Task Summary

**语言模型**：[Models](../../Seahorse/Models) 将应用界面语言收敛为五种，增加系统语言标识匹配；独立 AI 输出语言选项保留。

**语言与提示服务**：[Services](../../Seahorse/Services) 持久化界面语言、触发即时刷新，并使 Toast、通知和导入导出等提示使用可延后解析的文案；生成历史增加可选稳定错误代码与参数，保留旧格式兼容字符串。

**本地化基础与原生接线**：[Utilities](../../Seahorse/Utilities) 保留本地化键与消息模板，提供可编码的 AI 错误身份及旧模板恢复、按语言查找、默认分类展示、主菜单及辅助窗口标题同步，并让已呈现的 sheet/popover 独立观察语言更新。

**应用场景**：[SeahorseApp.swift](../../Seahorse/SeahorseApp.swift) 为 macOS 各窗口和 iOS 根界面注入语言环境，保留窗口及内容身份。

**界面组件**：[Views](../../Seahorse/Views) 补齐面板、动态标签、提示和辅助功能入口，删除语言切换要求重启的提示，并保留并行完成的分类标签布局。

**五语资源**：[Localizable.xcstrings](../../Seahorse/Localizable.xcstrings) 补齐五语 799 个键及格式参数，统一生成记录、风格和服务商等术语。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 复用 SwiftUI locale 与现有状态，原生桥接仅覆盖菜单和窗口标题；没有根视图身份重置或新增依赖。参见 Task Summary 与任务差异。 | 原生菜单需要兼容辅助功能缓存的公开旧接口，已限制处理范围。 |
| 稳定性 | A | 真实无服务商失败路径、旧格式及带参数错误在五语和重开后通过；五份资料语义不变；双平台构建通过。参见当前 Result 与 error-storage 证据。 | iOS 仅构建；未运行测试套件或在线 AI。未知后端与系统原始错误按既定边界保留。 |
| 完整性 | A | 799 键审计、19 个呈现入口、有内容历史详情及真实失败验证通过；单位按当前 locale 格式化。 | 未逐条触发所有业务提示或完成母语审校；排队与生成中固定状态仅静态检查。 |

## Result

- T1: 五种 UI 语言与独立 AILanguage 保留；error-storage/catalog-audit.json 核对 799 键，缺失、空值和参数位置类型错误为零。呈现层、历史与详情证据见 remediation；error-storage 新证据覆盖稳定错误身份、旧格式及带参数错误和当前 locale 的单位。
- T2: 既有弹窗与五窗口保留见 remediation。error-storage-matrix-results：简中真实生成缺少服务商失败、旧中文和日文错误、带参数错误随五语更新；五份 JSON 语义不变。reloaded-error-matrix-results：正常退出重开后同一真实错误 ID 仍保存 code=missingProvider 并随五语更新。byte-count-detail-matrix-results：大小单位与日期按当前 locale 显示，用户元数据保留。
- T3: error-storage/build-results.json：最终 macOS 和 iOS Simulator Debug 构建通过；799 键审计通过，真实失败的无服务商前置条件与落盘、旧格式、新参数、重开和五语单位对照均有原始证据。无在线 AI/测试套件；iOS 仅构建，生产签名公证未验证。
- Review gate: Passed — 独立只读 round-03 Findings none，明确 TR-1 至 TR-4 均 resolved 且无 Target 阻断风险；主会话审查后 check-evidence verified，并复核实际运行代码和五语资源与证据一致。报告已登记；当前自评与限制无变化。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 多场景语言与错误持久化兼容；TR-3/TR-4 已修正且有真实无服务商失败、重开及当前单位证据，需要新独立复核。
- Snapshot: snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/8b533efa138f17917084d0a852a9b85406c6f1e3a5da079bf70a32439124681d.json#8b533efa138f17917084d0a852a9b85406c6f1e3a5da079bf70a32439124681d
- Evidence: 当前 Result、自评及 error-storage 中 799 键审计、双平台构建、三组五语矩阵、真实错误落盘与身份记录。
- Task fingerprint: d7b5281d0c4ec77cd08e806e6ecc50106def73646ff047dc3cec1b35ef66397e
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/complete-localization-with-live-switching/reviews/round-01.md) | snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/c02d0e867a49cec1ff3f0ad4292cefa28f70a6106ace5b34b2281d7835b8aff9.json#c02d0e867a49cec1ff3f0ad4292cefa28f70a6106ace5b34b2281d7835b8aff9 | findings | 577bc6a6c68ab1c860beab641dc0dc1c11d305063a75bee5883f6ade79880aad |
| 02 | [Round 02](../artifacts/complete-localization-with-live-switching/reviews/round-02.md) | snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/50bffd4857ec8afa7543c1503a84701ff7cfcd6bdd1b9c5e4e151ed528113ac4.json#50bffd4857ec8afa7543c1503a84701ff7cfcd6bdd1b9c5e4e151ed528113ac4 | findings | 30453fb3670883e5dd41501718e1d8d9c3fb3477f530e1266d9f2870c340fde6 |
| 03 | [Round 03](../artifacts/complete-localization-with-live-switching/reviews/round-03.md) | snapshot:tasks/artifacts/complete-localization-with-live-switching/evidence/8b533efa138f17917084d0a852a9b85406c6f1e3a5da079bf70a32439124681d.json#8b533efa138f17917084d0a852a9b85406c6f1e3a5da079bf70a32439124681d | no blocking findings | 500725aeebf0e702de91b82fd32c34793eb39456c5b6f58d20c7eb83ed6d111f |

## Verification

- Passed: 第三轮报告无 findings 并确认全部既有问题解决；审查后受管快照、报告、实际运行 dylib 和五语资源身份复核一致；799 键审计复跑通过。当前 Result T1–T3 的双平台构建、真实失败/旧格式/参数/重开、多窗口弹窗草稿与单位证据均有效，自评与覆盖限制未变化。未运行测试套件或在线 AI，未提交推送发布。
