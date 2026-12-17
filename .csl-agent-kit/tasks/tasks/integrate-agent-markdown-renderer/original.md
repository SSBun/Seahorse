# 为 Agent 回复接入 SwiftStreamingMarkdown

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-12 12:38) |
| Artifacts | [Artifacts](../artifacts/integrate-agent-markdown-renderer/) |
| Kind | Task |

## Target
- [x] T1: Seahorse 的 Agent 面板使用 SwiftStreamingMarkdown 渲染回复，截图中的标签合并建议按两列表格显示，列表和带围栏的代码也按块呈现。
- [x] T2: 接入后的 macOS 应用按项目当前部署版本完成构建。

## Plan

1. 为 macOS 应用目标添加 SwiftStreamingMarkdown，并通过 SwiftPM 解析和锁定依赖。
2. 在 Agent 助手消息中使用库的完整 Markdown 视图，核对表格、列表和代码块。
3. 用现有 Seahorse scheme 构建，并在隔离窗口通过 Agent 的正常消息入口验证。

## Execution Log

### 001 — 确认接入范围

用户回复「yes」，同意接入已收到的完整回复渲染。当前消息正文由 `AttributedString` 以行内模式处理。SwiftStreamingMarkdown 0.7.0 的声明最低为 macOS 14，低于 Seahorse 的 macOS 15.2 部署目标。采用该版本的 `MarkdownView`。

### 002 — 确定依赖引用

SwiftPM 拒绝按语义版本解析 `0.7.0`，原因是上游清单的 HighlightSwift 指向提交版本。已改用 GitHub `v0.7.0` 标签指向的原始提交 `5f7c04e0558df6146f90d482edb62cb456986bda`，继续解析和构建。

### 003 — 原生界面和构建验证

Xcode 26.2 构建通过并生成 macOS 15.2 部署目标的应用。构建验证使用单次宏验证选项。本机默认 Xcode 构建在首次使用时要求启用 EquatableMacros。发布工作流只为托管 runner 写入锁文件中该宏的指纹，已运行隔离的脚本片段进行比对。隔离窗口显示两列表格、编号列表、代码块和书签结果卡，503 响应显示普通错误卡。详见[验证记录](../artifacts/integrate-agent-markdown-renderer/evidence/verification.md)。

## Task Summary

**Seahorse Agent** 在 [Agent 面板](../../Seahorse/Views/AgentPanelView.swift) 使用 SwiftStreamingMarkdown 渲染完整助手回复，错误卡使用普通文本。

**Xcode 工程** 在 [Seahorse.xcodeproj](../../Seahorse.xcodeproj/) 添加所选版本的固定提交，并锁定其依赖。

**发布构建** 在 [构建工作流](../../.github/workflows/build.yml) 为 GitHub 托管 runner 写入 Equatable 宏的精确指纹。

## Self Assessment

| 维度 | 评级 | 根据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | A | Agent 直接使用库的完整消息视图。构建接入沿用 Xcode 和现有发布工作流。 | 上游版本包含提交依赖和编译期宏，需要固定提交及发布 runner 的宏指纹。 |
| 稳定性 | A | 构建、实际消息入口和表格、列表、代码、书签卡与错误卡已核对，原依赖锁定版本一致。 | 本机验证采用单次宏验证选项。发布工作流仅验证配置和生成内容，未在 GitHub 运行。 |
| 完整性 | A | 两条目标已有本地构建和隔离窗口证据，现场复制入口在无障碍树中可用。 | 未点击复制和打开结果，因为两项会影响宿主桌面或实际资料库。 |

## Result

- T1: 使用已编译的 Agent 面板经 Swift AgentService 收取本地夹具回复。无障碍树显示表头 Merge from 和 Keep 分属两列，表格共 12 行，截图核对列表、Swift 代码块和书签卡。HTTP 503 显示普通错误卡。详见证据目录。
- T2: Xcode 26.2 以锁定依赖完成 Seahorse Debug build，Swift 和链接目标为 macOS 15.2。受本机首次宏启用限制，验证命令使用单次宏验证选项。发布工作流的精确宏指纹已在临时目录比对锁文件。

## Block

- Reason: 当前 Pi 会话缺少可启动全新、工具只读的独立审查子代理的能力。未发起审查，当前实现、构建及原生窗口证据已记录。
- Unblock when: 可启动具备实际只读限制和当前快照访问权的全新 Reviewer，复核锁定内容后发起独立审查。
- Review gate: Required — 发布工作流新增精确的编译期宏信任项，需独立只读审查。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Stale
- Reason: 新增编译期宏，且在发布工作流中显式启用被锁定的 Equatable 宏指纹。独立审查需核对授权范围、依赖锁定和工作流执行边界。
- Snapshot: snapshot:tasks/artifacts/integrate-agent-markdown-renderer/evidence/c0a41ea7ae7db38396e2dfe2ba22b3d72dc05324cee3233b184959f53da6ca69.json#c0a41ea7ae7db38396e2dfe2ba22b3d72dc05324cee3233b184959f53da6ca69
- Evidence: Result T1–T2、自检表、隔离窗口截图及验证记录。
- Task fingerprint: b09526aae5ff2abc51fae0c9883cb51733087553310a406d799dfd05bf2c5574
