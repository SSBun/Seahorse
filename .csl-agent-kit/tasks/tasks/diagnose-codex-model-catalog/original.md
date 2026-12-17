# 排查 Codex 模型列表陈旧

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-12 10:53) |
| Kind | Task |

## Target
- [x] T1: 查明设置页 Codex 模型列表的数据来源、刷新及筛选路径，解释只显示旧模型的原因与证据限制。

## Execution Log

- 只读诊断，无产品改动。截图显示七个模型，与本地依赖内置目录完全一致。
- 设置编辑器 task 调用 AgentService.codexModels，经本地 GET /agent/providers/codex/models 到 helperServer.ts:179；该路由直接返回 getBuiltinModels("openai-codex")，没有调用上游模型接口。
- MCPHelper/package.json 固定 @earendil-works/pi-ai 0.80.7。实际 node_modules 的 providers/all.js:48 读取生成的 MODELS 对象，openai-codex.models.js 内只有截图七种模型。
- AgentProviderEditorView 的 agent 用途不裁减模型；CodexModelPickerView 只按用户搜索过滤。重新打开编辑器会重取本地目录，无法更新依赖自带内容。
- agentRuntime.ts:438 对同一目录执行 find，缺失模型报 Unsupported Codex model；codexImage.ts:22 也使用同一目录校验。

## Task Summary

当前实现的模型来源是固定版本依赖的静态快照。旧目录同时约束展示和运行时接纳，必须同步处理；仅刷新界面或补名称不能完整支持新模型。未连接上游验证账号实际可用模型，也未核对截图对应安装包字节；结论基于当前源码、锁定依赖与截图一致性。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 只读追踪直接调用链，无产品修改。 | 无重大已知缺口。 |
| Stability | A | 路由、静态目录、显示筛选、运行时校验互相印证。 | 未运行已安装应用或向上游发请求。 |
| Completeness | A | 已解释列表陈旧原因和仅改显示不够的原因。 | 账号上游实际模型范围仍未知，不承诺任意新模型可用。 |

## Result

- T1: 已追踪设置页到本地helper路由、固定0.80.7依赖静态目录和最终运行校验。目录七项与截图一致；没有上游目录请求。未核对安装包或账号服务端实际目录。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 只读诊断，无产品文件更改。
- Snapshot: no-file:codex-catalog-source-and-installed-dependency-0.80.7
- Evidence: Execution Log 中源码与依赖行号
- Task fingerprint: 61e447b34db7810dc734461dea099d63e0d517cff62cdf91c150d6f0c8346e72

## Verification

- Passed: 重新核对 helperServer 179-196、agentRuntime 438-442、providers/all.js 48 和设置筛选；未运行测试或上游调用。
