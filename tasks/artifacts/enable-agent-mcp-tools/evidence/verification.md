# Agent 内置 MCP 验证

## 构建

- 工作区基线 `d94213f4509f`，检查的是任务快照所列工作区内容。`helperServer.ts`、`helperServer.test.ts` 和 `AgentService.swift` 同时含有独立的 Provider 模型目录改动。本任务验收范围只覆盖 Agent 对话和 MCP 工具操作。
- `npm --prefix MCPHelper run build`、`swiftc -parse`、本地化目录 JSON 解析及 `git diff --check` 均通过。
- Xcode 26.2 使用 `xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO build`，返回 `BUILD SUCCEEDED`。最终 Swift Debug 动态库 SHA-256 为 `588edeacc11852226209672316f9123151a64488c80e999ea721ef5a599f18fa`。
- 单元测试与项目测试套件未运行。额外对现有 TypeScript 测试文件执行严格类型检查时，`AgentRuntime` 旧用例仍有 `StreamFn` 的异步返回类型错误。对基线同样的文件执行同一命令，重现同一组 9 条错误。

## 隔离运行

使用最终 Debug 动态库里的 `AgentService`、`MCPBookmarkBridgeService` 和 `JSONStorage`，真实 Node helper HTTP 路由、本地脚本化 OpenAI 兼容模型和临时 JSON 资料库。

- `/agent` 和 `/mcp` 公布同样的 12 个 Seahorse 工具，关闭外部 MCP 后 `/agent` 仍返回实际书签 ID。单轮先搜索书签、再请求编辑许可，批准后收藏状态和书签结果 ID 回到 Swift 客户端。
- 首轮返回相似标签建议。跳过不写入，批准只执行一次。外部令牌、其他会话、无效和重复提交的确认 ID 均未触发写入。
- 源标签关联的三件素材迁移到保留标签。覆盖书签、图片、废纸篓文本和一条智能收藏规则。同一素材已有目标标签时保留一份，无关标签、收藏状态和废纸篓状态保持原样。
- 不存在的来源标签由面板返回桥接错误，外部 MCP 调用也返回错误。批准后发现项目废纸篓状态变化时拒绝删除。
- 使用同一存储实现注入文件写入失败。素材写入失败时原关联和来源标签均仍在。最后的标签文件写入失败时，已迁移素材和智能收藏仍关联目标标签，来源标签保留。重新载入资料库并重试可完成合并。

## 原生面板

在隔离 SwiftUI 宿主中打开编译后的 `AgentPanelView`，连接相同的本地 helper 和模拟模型。使用后台无障碍操作验证了建议问题、真实来源及保留标签名称、跳过和应用后的状态。宿主注入模拟 Provider，输入区的 Provider 标签仍读取宿主自己的设置。线上模型对标签相似度的判断和模型服务可用性未实测。

- [合并确认界面](merge-preview.png)
- [跳过及应用结果](merge-result.png)
