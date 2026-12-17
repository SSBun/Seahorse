# Raycast 书签显示海报图片

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-09 10:58) |
| Kind | Task |

## Target
- [x] T1: Raycast 插件中的书签在有海报图片时显示海报图片，替代默认书签图标。

## Scope

仅修改 Raycast 插件图片展示。无海报或加载失败时显示默认书签图标，保留搜索、打开、复制及刷新操作。

## Plan

1. 确认书签海报来源，调整解析与网格展示。
2. 执行类型检查、构建和差异检查，记录验证边界。

## Decisions

用户已确认完整目标。使用 Seahorse 原生卡片同源的 metadata.imageURL，仅接受 HTTP/HTTPS 图片地址。

## Execution Log

### 001 — 完成图片来源修正

原插件仅解析 favicon，原生卡片使用 metadata.imageURL。已改为海报字段并移除网格大留白，保留 Raycast 内置失败回退。仅修改插件两个源文件，工作区其他已有修改未调整。

### 002 — 验证结果

插件目录的 npm run check 与 npm run build 成功，git diff --check 成功。静态核对从 items.json 到 Grid.Item 的图片字段和无图回退，以及未变的搜索及动作。未运行测试，未进行 Raycast GUI 验证，远程图片可用性仍取决于来源站点。

## Task Summary

**Raycast 插件**：[raycast-extension](../../raycast-extension/) 从书签元数据读取海报 URL，替换原 favicon 来源，并取消网格图片留白；保留默认图标回退及已有操作。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 复用现有元数据及 Raycast 图片回退，只改两个文件，无新依赖。 | 无已知实质缺口。 |
| Stability | A | 类型检查、构建、差异检查成功；无图和无效协议回退路径明确。 | 未观察 Raycast GUI，外部图片服务可能失败，但可回退图标。 |
| Completeness | A | 解析的 poster 直接传入 Grid.Item，搜索和动作保持不变。 | 已确认代码和构建产物，尚未验证宿主内视觉效果。 |

## Result

- T1: 静态确认 items.json 的 metadata.imageURL 经 HTTP/HTTPS 校验写入 poster 并传至 Grid.Item.source；缺失或加载失败回退 Icon.Bookmark。插件类型检查和构建成功，搜索和动作无变动；未进行宿主 GUI 验证。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 单一图片来源修正，边界明确且可逆
- Snapshot: bookmarks.ts sha256 fd1b18c95e1f533278ddcb05d47b8da8126167412254859d0fdc313ccd8c1998; search-bookmarks.tsx sha256 41bd0805b9535c4c4fe64b1f7b6a5c3e29e9883b122c50527878b6ed93edeccb
- Evidence: npm --prefix raycast-extension run check/build 均成功，git diff --check 成功，已核对数据来源及直接展示消费者
- Result clarity: 用户确认海报优先与默认图标回退
- Bounded impact: 只变更图片字段和网格留白，不改数据存储及动作
- Low risk: 展示变化可逆，无数据写入或权限变化
- Sufficient verification: 类型检查和 Raycast 构建通过，静态链路及回退分支明确；GUI 未验证
- Task fingerprint: 38a40844a171709d5f016b9dfa1d8fbc4933fc3834c18e8081e58270d72cfaa1

## Verification

- Passed: 最终差异仅包含两个插件源文件；已核对 SHA256 和构建结果，无后续源文件修改。未运行测试或 GUI 验证。
