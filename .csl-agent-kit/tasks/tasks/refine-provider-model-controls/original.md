# 调整模型列表按钮并新增提供方测试

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-12 11:37) |
| Artifacts | [Artifacts](../artifacts/refine-provider-model-controls/) |
| Kind | Task |

## Target
- [x] T1: Model List 按钮与模型输入框同行；提供方配置窗口左下角提供 Test Provider，使用当前草稿配置发起轻量请求并显示成功或失败，不保存配置。

## Scope

仅调整提供方编辑窗口及新增轻量诊断入口，不改变提供方保存、登录或模型列表逻辑。保留已有工作区修改，不提交或发布，不运行测试套件。

## Plan

1. 模型输入与 Model List 同行；用固定底部操作区明确左侧测试和右侧取消/保存。
2. 使用当前草稿测试提供方，显示结果并随配置编辑清除过期结果；关闭窗口取消请求。
3. AI 和 Codex 路由模型发送最小文本请求；OpenAI 图片模型检查模型访问，明确不等同于图片生成验证。
4. 两端构建、实际 HTTP 诊断和隔离原生界面检查已完成；下一步为当前快照的 R2 独立复核，等待真实可用的只读 Reviewer 启动能力。

## Decisions

- 测试不调用保存回调，也不读取当前已选提供方覆盖草稿。
- 图片配置的轻量测试不触发图片生成，结果明确显示检查范围。
- 当前会话仍没有独立只读 Reviewer 启动工具，先完成可执行的实现与主 Agent 验证，完成门禁等待该能力。

## Execution Log

### 001 — 入口与范围

用户确认后激活任务。确认编辑器拥有草稿和模型绑定，原 Cancel/Save 由系统 toolbar 放置。新增测试采用无工具、无持久会话的独立请求，使用传入配置；模型列表按钮移动不改变目录查询。当前工作区包含上一轮模型配置和其他并行任务改动，将以局部修改保留。

### 002 — 界面与轻量测试实现

Model List 和输入框改为同行，底部操作区左置 Test Provider、右置 Cancel/Save。新增草稿测试服务和认证 Helper 路由，按用途执行最小文本请求或图片模型访问检查，结果明确范围。查询不调用保存，不接入资料库工具。编辑、连接变化与视图生命周期取消旧请求，结果绑定请求 ID。

### 003 — 构建与 HTTP 验证

TypeScript 和最终 macOS Debug 构建通过。实际 Helper 对本地 OpenAI/Anthropic 诊断服务完成草稿模型、错误凭据、图片访问与认证拒绝观察；真实 Codex gpt-6.2-sol 最小请求成功。首次诊断因 SDK 缓存 WebSocket 导致退出超时，改为 SSE 后请求和退出均成功，未生成图片。结果见 evidence/provider-test-smoke.json。

### 004 — 隔离界面验证

agent-desktop 未安装，改用 cua-driver 在独立原生诊断窗口编译生产编辑器和选择器，认证、网络和保存使用替身。AX 确认输入与 Model List 中心 Y 相同，测试和 Cancel/Save 位于同一底行；观察测试中、绿色成功和红色失败。真实应用配置未操作。AXSetValue 没有证明草稿绑定更新，未将其计为取消验证。详细证据见 evidence/verification.md。

### 005 — 完成门禁

新增 8 个界面文案键均包含五语，JSON 和差异空白检查通过。没有运行单元测试或项目测试套件。当前会话仍没有独立子 Agent 启动和只读隔离工具，R2 复核未派发，保留审查义务和可恢复证据，不标记完成。

## Task Summary

**提供方编辑窗口**：[Seahorse/Views/Settings](../../Seahorse/Views/Settings/) 将 Model List 移至模型输入右侧，并新增固定底部测试、取消和保存操作区；测试状态绑定草稿，取消或编辑后不使用旧结果。

**测试请求桥接**：[Seahorse/Services](../../Seahorse/Services/) 新增显式草稿配置的轻量测试 API、结果范围和超时；不依赖已保存提供方，不调用配置保存。界面文案在 [Seahorse](../../Seahorse/) 的现有五语目录中补全。

**Helper 诊断能力**：[MCPHelper/src](../../MCPHelper/src/) 增加认证测试路由及独立探测模块，复用现有传输层完成无工具文本请求或图片模型访问检查；一次性 Codex 检查使用 SSE，并支持超时和断开取消。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 复用既有草稿、认证和请求传输；仅增加专用轻量诊断模块和固定底部操作区，无新依赖。 | 图片提供方采用模型访问检查，结果需保留范围说明，不能等同生成验证。 |
| Stability | A | 两端构建、真实 Codex 请求、本地兼容 HTTP 成败和认证边界、隔离原生界面状态均已观察。 | 没有运行测试套件；取消时序及真实应用保存未自动化，独立 R2 复核缺少工具。 |
| Completeness | A | 请求的同行按钮、改名、左下测试入口、当前草稿测试和成败状态均已实现且有界面/网络分层证据。 | 界面服务为替身，真实网络由 Helper 独立验证；未对所有语言布局和所有提供方账号实测。 |

## Block

- Reason: 实现与主 Agent 检查已完成，但当前会话未提供独立子 Agent 启动和真实只读工具限制能力，无法执行跨 Swift/Helper 的 R2 复核。
- Unblock when: 获得全新独立 Reviewer 的启动、只读隔离与当前快照访问能力后执行 task-review，解决发现并完成最终验证。

## Result

- T1: 生产编辑器在隔离原生窗口中确认输入与Model List同行、左下Test Provider和右侧Cancel/Save；测试中、成功、失败状态可见。真实Helper路由的草稿文本、图片访问及认证错误诊断通过，Codex真实最小文本请求成功。两端构建通过；未运行单元测试，未操作真实配置保存。详见evidence/verification.md；独立复核待可用工具。
- Review gate: Required — R2；当前无独立只读Reviewer启动工具，未派发复核。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 新增草稿配置到Helper的认证请求与轻量推理、超时取消和图片检查范围，需独立复核。
- Snapshot: snapshot:tasks/artifacts/refine-provider-model-controls/evidence/202f4686c64e9779fca890faca18e40e8e12e882dc6ad1761fa4c8687e42a548.json#202f4686c64e9779fca890faca18e40e8e12e882dc6ad1761fa4c8687e42a548
- Evidence: Result T1、Self Assessment、evidence/verification.md、原生窗口与Helper诊断证据。
- Task fingerprint: 31076caa2aa44fd5ea6693c7a5719af022eb5966daa439c28ff9c903c08a7c9f
