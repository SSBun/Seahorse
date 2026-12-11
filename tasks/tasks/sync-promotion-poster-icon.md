# 同步宣传海报中的当前应用图标

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-11 11:12) |
| Artifacts | [Artifacts](../artifacts/sync-promotion-poster-icon/) |
| Kind | Task |

## Target
- [x] T1: 宣传海报使用当前应用图标，现有宣传内容和布局保持一致

## Scope

同步 GitHub 仓库 SSBun/Seahorse 的 Social preview，保留现有宣传文案和布局。不修改应用图标，不提交或推送代码。

## Plan

1. 核对本地封面、内嵌图标和 GitHub 实际使用的图片。
2. 在用户确认远程替换后，将已准备好的本地 PNG 上传到 GitHub Social preview。
3. 核对线上图片及分享元数据，更新素材状态说明并完成验收。

## Execution Log

### 001 — 确认差异与准备上传

用户已确认完整目标。本地 social-preview.png 为 1280×640，视觉检查显示当前应用图标、原海蓝背景和原文案。SVG 内嵌图标与当前 AppIcon 的 SHA-256 均为 db25b505642595a8d2f874d0e3726a944b6125438a7d73c10c48ba65fe5bcca2。本地 PNG 散列为 81617738908bfca43265d7bc7fc3ba247e625ae06469957f9f62f5ce9ddff163。

公开仓库当前 og:image 仍为 https://repository-images.githubusercontent.com/1110304379/5ef399b3-66f4-426a-b3cb-45bb63ef646b，实际返回图片散列为 4ec7e6409913c8aca459cb3317850cb1437a42d7970eadda05a548dd42f2e0e7。GitHub 独立保存的远程封面尚未替换。本地修改或推送不会自动更新该设置。

已通过 ego-browser 空间 39 打开正确仓库的 General 设置，确认 Social preview 上传入口 repo-image-file-input 存在。尚未上传或改变远程设置；准备向用户展示现成图片并确认远程替换。

### 002 — 远程更新与验证

用户明确确认上传。初次设置文件返回 GitHub 图片处理错误；刷新后通过 Edit → Upload an image 正式文件选择器上传成功。上传状态恢复 is-default，设置预览地址与公开仓库 og:image、twitter:image 均更新为 https://repository-images.githubusercontent.com/1110304379/7b78a456-c014-46d5-9728-e994a388da33。

已下载并目视检查线上 PNG，其 SHA-256 为 81617738908bfca43265d7bc7fc3ba247e625ae06469957f9f62f5ce9ddff163，与准备好的本地 PNG 完全相同，保留原文案和布局。证据保存在 ../artifacts/sync-promotion-poster-icon/evidence/remote-verification.json 和 remote-preview.png。素材说明已改为实际远程状态。未运行测试，未修改应用或提交推送；未验证第三方分享缓存刷新。

## Task Summary

**GitHub 分享封面**：SSBun/Seahorse Social preview 已替换为现有新版海报，公开分享元数据和实际图片均已核对。

**素材说明**：[素材目录](../../docs/assets/) 更新远程封面地址、散列和维护说明，删除仍待上传的过时状态。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | A | 复用既有海报，仅上传远程并修正状态说明。 | 未建立自动上传流程。 |
| 稳定性 | A | 公开 og:image、twitter:image 与设置预览一致，线上 PNG 散列与本地完全相同。 | 第三方平台缓存不在本次验证范围。 |
| 完整性 | A | 当前应用图标已反映于实际线上海报，文案和布局由相同字节保证保留。 | 未运行测试；本次不涉及应用逻辑。 |

## Result

- T1: 公开 og:image 和 twitter:image 均指向 7b78a456-c014-46d5-9728-e994a388da33；下载 PNG 与本地新版海报 SHA-256 同为 81617738908bfca43265d7bc7fc3ba247e625ae06469957f9f62f5ce9ddff163，目视检查当前图标、原文案与布局一致。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 既有公开品牌图片的可逆替换及状态文档同步。
- Snapshot: external:7b78a456-c014-46d5-9728-e994a388da33#81617738908bfca43265d7bc7fc3ba247e625ae06469957f9f62f5ce9ddff163
- Evidence: tasks/artifacts/sync-promotion-poster-icon/evidence/remote-verification.json；remote-preview.png；docs/assets/README.md
- Result clarity: 用户确认现有新版海报上传为仓库公开分享封面，内容布局保持。
- Bounded impact: 仅替换 SSBun/Seahorse Social preview 并更新素材状态说明。
- Low risk: 公开非敏感品牌图，可重新上传恢复，不改代码、权限或用户数据。
- Sufficient verification: 公开两种元数据、远程下载散列和目视检查通过，git diff --check 通过。
- Task fingerprint: 38fd14b3b997962f33128e3ec699f52836235087725464a10afccb5357cd76b9

## Verification

- Passed: 线上 PNG 与本地封面完全相同；素材文档已同步；任务 check 和 diff 检查通过。第三方缓存未验证，未运行测试，未提交推送。
