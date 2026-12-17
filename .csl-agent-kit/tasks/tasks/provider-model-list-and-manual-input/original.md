# 模型改为提供方列表与手动输入

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-12 11:10) |
| Artifacts | [Artifacts](../artifacts/provider-model-list-and-manual-input/) |
| Kind | Task |

## Target
- [x] T1: 移除内置模型目录，允许从对应提供方模型列表选择或手动输入模型 ID；列表不可用时仍能保存，运行时不因模型未收录而拒绝。

## Scope

覆盖 Codex、OpenAI Compatible、Anthropic Compatible 的模型配置，以及 Codex AI/解析和图片请求的本地目录校验。保留认证方式、已有配置和当前工作区无关改动。不提交或发布，不运行测试套件。

## Plan

1. 核对提供方模型目录协议与输入、保存和请求路径。
2. 添加提供方目录查询，统一可输入模型字段与可选目录选择。
3. 移除 AI/图片运行时内置目录校验，保留空值与认证检查。
4. 执行 TypeScript 与 macOS 构建、定向非测试诊断；更新必要的既有测试契约但不运行测试。
5. 等待可启动的独立只读 Reviewer 完成 R2 复核；当前会话未提供该能力，保留 Required 审查义务并阻塞完成门禁。

## Decisions

- 提供方目录为可选输入来源，不能成为手动模型的白名单；查询失败不影响保存已有手动值。
- 不再将图片输入能力作为图片生成能力的证据或筛选条件。

## Execution Log

### 001 — 范围与入口核对

用户确认完整目标后开始执行。当前工作区已有 Agent/MCP 工具和界面等其他修改，将以局部 edit 保留。确认内置目录依赖位于 helperServer、agentRuntime 和 codexImage；配置界面只允许 Codex 从静态列表选模型。Codex 官方源码以 GET models 和 client_version 查询目录；兼容 API 使用对应模型目录及认证头。

### 002 — 实现与协议贯通

增加 providerModels 目录适配器及本地 POST 路由，Codex 使用账号目录，兼容提供方使用各自模型接口与认证。配置界面新增通用可编辑模型 ID 和按需目录选择，查询失败只显示提示。AI 与图片入口移除 getBuiltinModels 白名单，保留空值与认证检查。共享 Codex 账号 ID 解析，不引入依赖。修订既有测试契约并新增目录分页及错误边界测试，但未运行测试。

### 003 — 构建与实际目录验证

TypeScript 构建、最终 macOS Debug 构建和差异空白检查通过。实际使用 Seahorse 当前 Codex 登录信息获取 13 项服务端模型，包含 GPT-6 系列；本地 Helper 路由诊断覆盖兼容提供方认证、分页、404 和本地 401。手动提供 gpt-6.3-astra 可构造 Agent。四个新文案有五语，JSON 检查通过。详细观察及边界保存在 evidence/verification.md。

### 004 — 验证限制与复核能力

没有运行单元测试、真实推理、图片生成或完整 GUI。目录、Helper、图片测试文件单独类型检查通过；历史 Agent runtime 测试在加入额外类型检查时有 9 个 streamFn 联合类型错误，撤回本任务对该测试的模型修改后仍相同，保留该问题且不计通过。当前工具清单没有独立子 Agent 启动或只读限制配置能力，未能派发 R2 Reviewer；完成门禁保持阻塞。

## Task Summary

**Helper 模型查询与请求**：[MCPHelper](../../MCPHelper/) 新增提供方目录适配器，改用认证的动态目录请求；Codex Agent 与图片生成按输入模型 ID 请求提供方。没有修改 OAuth 登录方式或依赖版本。

**设置与服务桥接**：[Seahorse](../../Seahorse/) 统一 AI/图片的模型输入与可选提供方目录选择，新增通用 Swift 目录请求及描述对象，移除错误的图片能力筛选，保留原有保存和连接流程，并补充五语文案。

**验证契约**：[MCPHelper/tests](../../MCPHelper/tests/) 和 [SeahorseTests](../../SeahorseTests/) 更新模型目录接口与未知模型的用例，新增目录认证、分页、失败和游标边界用例；仅做相关类型检查，未执行测试。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 单一提供方目录适配器、共用模型输入和既有保存流程，无新依赖，应用源码不再调用内置目录。 | SDK 内部仍包含它自己的静态资源，但应用不以其作为目录或模型白名单。 |
| Stability | A | 实时 Codex 目录、Helper HTTP 诊断、未知模型 Agent 构造、两端构建及源码调用链相互印证。见 evidence/verification.md。 | 未实际运行 GUI、推理及图片生成；历史 runtime 测试类型检查有既有失败；R2 独立复核未完成。 |
| Completeness | A | 三种提供方支持手动输入及按需目录查询，查询失败不阻止保存；AI/图片白名单同时移除，手动输入不依赖目录。 | 不承诺任何手动 ID 均被提供方接受，也未验证每种模型的能力；完成状态等待独立复核。 |

## Block

- Reason: 已实现并完成主 Agent 自检，但当前会话没有可启动的独立只读 Reviewer 工具，不能执行跨 Swift/Helper 认证目录与模型接纳改动所需的 R2 复核。
- Unblock when: 获得可启动的全新独立子 Agent、真实只读工具限制和当前快照访问能力后，按原目标执行 task-review；解决发现并完成最终验证。

## Result

- T1: 实现三类提供方的手动模型字段和目录查询；列表失败不改变输入或保存条件，Codex AI/图片请求不再查内置目录。实时账号目录返回13模型，Helper诊断覆盖分页/认证/失败，手动gpt-6.3-astra构造成功，TS与macOS Debug构建通过。未运行GUI、推理或测试套件；独立复核尚缺能力，详见evidence/verification.md。
- Review gate: Required — R2；当前会话没有独立只读 Reviewer 启动能力，尚未派发，不能记录 Passed。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 跨 Swift 配置、Helper 认证目录请求、Codex Agent 与图片模型接纳边界变更，需要独立复核。
- Snapshot: snapshot:tasks/artifacts/provider-model-list-and-manual-input/evidence/ba8fb1141b74ed835a4a03a558ca905e72fc39266d4865d16c772467cace566f.json#ba8fb1141b74ed835a4a03a558ca905e72fc39266d4865d16c772467cace566f
- Evidence: Result T1、Self Assessment、evidence/verification.md 及实际目录和路由诊断。
- Task fingerprint: 747668b22e6ea98eedb9d98f82647e4617dd7e5a1306db92180868758b0b659d
