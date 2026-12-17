# 使用原生 macOS 组件改进 Agent 聊天面板

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-03 12:28) |
| Artifacts | [Artifacts](../artifacts/refine-native-agent-chat-panel/) |
| Kind | Task |

## Target
- [x] T1: Agent 聊天面板参考用户指定的 shadcn Chat 示例改善布局与交互，使用原生 macOS 组件实现
- [x] T2: 现有聊天与书签结果操作保持可用，改动通过构建及适当界面验证

## Scope

仅修改原生 Agent 面板和必要窗口尺寸，保留现有 AgentService 请求及书签详情路由。不扩展 AI 后端能力，不提交、推送或发布，不运行测试套件。工作区既有 Provider 配置、设置布局和其他任务记录由并行任务持有，保持其内容。

## Plan

1. 依据参考页面整理原生对话、空状态及输入布局。
2. 构建并检查实际窗口在深浅外观、窄宽尺寸和请求状态下的表现。
3. 自查请求与结果路由、记录验证边界并完成相应审查。

## Execution Log

### 001 — 参考与布局实现

用户 yes 确认目标。已通过 ego-browser 查看指定 Chat 页面与截图，其结构包括对话空状态、独立多行输入区和消息滚动区域。现有 AgentPanelView 在根视图限制最大宽度600，可能在较宽窗口留下两侧空白；此次根视图铺满窗口，仅对消息内容限制阅读宽度。已实现原生工具栏新对话、提示词填入、用户气泡与助手响应层次、复制响应、搜索中反馈、回到底部和带 Provider 信息的多行输入区，保留 AgentService.send 与书签打开路径。窗口默认值改为520×720。初次构建正在进行，尚未验证实际界面。

### 002 — 原生编辑器与验证隔离

前两次 Debug 构建通过。实测多行 TextField 的 Shift-Return 也触发提交；改为 TextEditor 后普通 Return 换行正常，但 Cmd-Return 的 SwiftUI keyboardShortcut 未触发发送。现改为最小 NSViewRepresentable/NSTextView 桥接，仅拦截 Command-Return，并在输入法 marked text 状态下交回原生处理；第三次构建通过，待复验。初步 GUI 已确认提示词填入、输入启用发送按钮及未配置 Provider 的错误展示。

通过启动参数强制 Light 时，主窗口在 AppearanceManager 初始化中发生 AttributeGraph abort，调用栈尚未进入聊天界面；未改外观管理代码，将在启动后通过设置切换外观。首个 CFFIXED_USER_HOME 实例证明文件目录隔离，但后续观察到 Provider 偏好仍与同 Bundle ID 相关，因此后续改用独立 Bundle ID `com.csl.cool.Seahorse.NativeChatCheck` 的临时应用副本与独立 home；只修改临时 Info.plist 的名称和标识，不改可执行代码，不接触正式资料库或账号。

### 003 — 交互复验与滚动收敛

原生 NSTextView 桥接已实际验证普通 Return 换行、Command-Return 发送；未配置 Provider 的隔离实例展示用户消息和错误卡片，发送后输入清空且按钮禁用，新对话回到空状态。已在应用启动后切换 Light/System，确认浅色与深色截图；窄窗口实际约382×562 pt、宽窗口920×740 pt可用。

长对话实验中，基于偏移量判断“Latest”的候选存在安全区误差；临时日志观测到内容偏移与可见区域相差52 pt。后续候选没有提供值得保留的收益，因此最终移除自定义底部判断、跟随状态与浮动按钮，保留原生滚动，并按实际内容高度变化定位尾部。最终使用普通 VStack 保证末尾锚点已经布局；第十轮构建与最终复验正在进行。临时诊断代码已移除。真实 AI 成功回复、书签结果点击和系统输入法组合态未作端到端实测；请求及结果路由仍需以静态追踪和独立审查补充，不将这些项目记为已运行通过。

### 004 — 最终构建与自查

最终第十轮 Debug 构建通过。运行副本的主可执行文件和 Seahorse.debug.dylib SHA-256 与构建产物一致，确认只有临时 Info.plist 名称/Bundle ID 不同。再次验证建议问题填入、Return 换行、Command-Return 发送、四轮本地错误对话、新回复完整显示、原生滚轮浏览历史、新对话重置；重新核对最终产物的深浅外观和约382×562、920×740 pt窗口。普通 VStack 的内容高度回调保证尾部布局已完成，不保留浮动 Latest 控件或临时诊断。未配置 Provider 时在真实服务配置校验阶段失败，未发送真实模型请求。检查后隔离外观恢复 System。

[验证摘要](../artifacts/refine-native-agent-chat-panel/evidence/verification.log)和[界面观察](../artifacts/refine-native-agent-chat-panel/evidence/ui-checks.json)记录实际检查与未验证范围；[任务差异](../artifacts/refine-native-agent-chat-panel/evidence/changes.diff)仅含本任务三个源文件。原始构建日志为 `/tmp/seahorse-native-chat/build-10.log`。未运行测试、提交、推送或发布，未替换正式运行应用。作者自查已核对原始目标、结果展示和调用链，接下来冻结源文件交独立只读审查。

## Task Summary

**聊天面板**：[视图](../../Seahorse/Views/)重做空状态、提示问题、消息层次、原生工具栏、多行输入卡片、请求反馈和书签结果展示，保留既有 Agent 请求与详情路由。

**原生输入组件**：[组件](../../Seahorse/Views/Components/)新增 NSTextView 桥接，以原生换行、选区和输入法处理为基础，仅拦截 Command-Return 发送。

**窗口**：[应用入口](../../Seahorse/SeahorseApp.swift)将 Agent 窗口默认尺寸调整为520×720，面板铺满可用区域，内容保留阅读宽度。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 改动限于两个既有文件和一个原生输入组件，无新依赖和后端改动；移除无必要的底部判断候选，见 changes.diff。 | 不添加参考站点中的流式协议、附件或会话持久化。 |
| 稳定性 | A | 最终构建通过；隔离 GUI 检查键盘、错误路径、重置、历史滚动、两种外观及宽窄窗口；运行副本代码身份一致。 | 真实成功回复、书签点击、剪贴板和输入法组合态未端到端验证；强制浅色启动出现主窗口初始化崩溃，未改相关外观代码。 |
| 完整性 | A | 原生布局、消息、输入及请求反馈已实现并检查；原请求和结果路由静态保留，见验证摘要。 | 成功结果交互以静态追踪和待独立审查支持；未运行测试或真实模型请求。 |

## Result

- T1: 已参考指定shadcn Chat页面，以SwiftUI和NSTextView实现原生面板、空状态、建议问题、消息与结果卡片、多行输入和请求反馈；最终界面截图见evidence，未引入Web界面或依赖。
- T2: build-10.log构建成功；独立Bundle ID的相同二进制副本实测键盘发送/换行、错误路径、重置、历史滚动、宽窄和深浅外观；AgentService与书签详情路由静态保留。真实模型成功回复和结果点击等未端到端实测，详见evidence/verification.log。
- Review gate: Passed — 独立只读Reviewer 50091d84第01轮Findings none；主会话审查后check-evidence确认13文件快照一致、报告身份有效，补足Reviewer不能独立计算哈希的机械覆盖限制。其余成功路径与强制浅色启动验证限制保留，不声称运行通过。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 原生输入桥接与聊天状态、布局和滚动共同变化，需独立检查交互与既有调用链
- Snapshot: snapshot:tasks/artifacts/refine-native-agent-chat-panel/evidence/41908ecdc8963c68dfd060e112369097dd2b773082fd31508145657c42e02232.json#41908ecdc8963c68dfd060e112369097dd2b773082fd31508145657c42e02232
- Evidence: 任务Result与Self Assessment；verification.log和ui-checks.json记录检查版本、实际观察及限制
- Task fingerprint: 2077ebd98eec2a93235af74fdeba5f5934a7a5a25b435c5c41ba7470120cb33c

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/refine-native-agent-chat-panel/reviews/round-01.md) | snapshot:tasks/artifacts/refine-native-agent-chat-panel/evidence/41908ecdc8963c68dfd060e112369097dd2b773082fd31508145657c42e02232.json#41908ecdc8963c68dfd060e112369097dd2b773082fd31508145657c42e02232 | no blocking findings | 952f6c66fe5d5a3265a8d94b8b05089d4b361fa94291d5eda5e36360471c788f |

## Verification

- Passed: 最终源码与证据快照未漂移，独立报告已保存且校验通过；任务范围diff空白检查通过，build-10构建及T2界面证据保持适用，Self Assessment无变化。未运行测试、真实模型或发布操作；既有验证限制仍按记录公开。
