---
title: 项目基础信息
summary: Seahorse 的 Codex 集成、书签解析组件及 Provider 请求隔离。
---

- [2026-11-10] Seahorse 的 Codex 集成涉及 Agent 调用、授权连接状态及图片模型选择；`MCPHelper/src/helperServer.ts` 提供模型能力信息，`MCPHelper/src/codexAuth.ts` 处理授权状态、登录及断开连接。
- [2026-11-10] 书签 AI 内容解析入口为 `Seahorse/Services/AIManager.swift` 的 `parseBookmarkContent()`；书签 Agent、自动解析与批量解析是核对 Provider 路由时的不同功能入口。
- [2026-11-10] 书签解析已改为读取所选 Provider：Codex 复用 OAuth，OpenAI Compatible 与 Claude Compatible 使用各自配置；解析请求使用独立会话，不携带书签搜索工具，以隔离批量任务上下文，保留既有结构化结果处理。
