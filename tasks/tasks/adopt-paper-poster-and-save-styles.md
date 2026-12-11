# 保存三款海报风格并采用纸感插画封面

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-11 16:42) |
| Artifacts | [Artifacts](../artifacts/adopt-paper-poster-and-save-styles/) |
| Kind | Task |

## Target

- [ ] T1: 第3、4、5款作为全局SOP可访问的参考图保存，记录可复用风格并完成配置同步
- [x] T2: Seahorse本地分享海报及GitHub Social preview采用已选第3款，保留其内容并验证线上图片

## Scope

保存第 3、4、5 款为用户级 SOP 参考，维护可复用风格说明和分享封面 SOP 入口；采用现有第 3 款替换本地与 GitHub 封面，不重新生成，不修改应用图标。不改备份配置、不删除 socket、不使用 --replace。

## Plan

1. 保存旧封面及 SOP 备份，将三张已选参考图复制到用户 SOP 参考目录。
2. 完善风格库和分享封面 SOP 的参考入口，校验本地链接与参考图。
3. 采用第 3 款 PNG，导出符合 GitHub 大小限制的 JPEG，更新 SVG 包装及素材说明，上传并核对远程内容。
4. 完成配置同步。当前阻塞：恢复 restore-cli 的正常扫描及镜像状态后，重新运行 dry-run、backup 和 status，并核对本次 5 个 SOP 文件无差异。

## Execution Log

### 001 — 本地保存与封面替换

用户确认完整目标。已将第 3、4、5 款 1280×640 PNG 复制至用户 SOP 的 design/references/global-image-style/，新增纸感收藏插画、深海光影、复古印刷条目，保留既有 iTermate 风格。在 github-readme-best-practices 中增加三款参考图与风格库链接。修改前两份 SOP 与旧本地封面、素材说明已备份至任务 before/。

本地 social-preview.png 与第 3 款候选字节相同，SHA-256 为 e932de1d3a9b05cfa597bc3f14924a92a38ad575c5f29640343a6603869cf795。PNG 为 1619061 字节，超过 GitHub 页面 1 MB 限制，因此保留 PNG 并导出 554056 字节、质量 95 的 JPEG；目视检查文案和构图保持。SVG 改为内嵌当前 PNG 的自包含包装，说明不再声称文字可分层编辑。

### 002 — 远程上传与结果核对

已通过正确仓库 General → Social preview → Upload an image 上传 JPEG。公开 og:image 与 twitter:image 均指向 https://repository-images.githubusercontent.com/1110304379/ec5f5853-5e23-462d-b78f-b74970099d03。下载图片与本地 JPEG 字节相同，SHA-256 为 74dba3e14bced2e3293a682aa368d2f5b7d427735105254bd32cbd3f2c93efa3。证据见 local-assets.json、remote-verification.json 和 remote-preview.jpg。素材说明已更新。

### 003 — 配置同步阻塞

PATH 中没有 restore-cli，使用本机 restore 仓库既有 dist/index.js（CLI 名称 restore-cli）执行。dry-run 和 backup 均返回 UNSUPPORTED_SOURCE_TYPE / csl-agent-kit:configuration。只读检查发现 ~/.csl-agent-kit/guards/s/ 中有 socket，扫描器不支持该类型。status 另返回 MIRROR_LAYOUT_MISMATCH / Mirror contains unexpected entries。日志见 backup.log 和 backup-status.log。未改备份配置、删除 socket 或使用 --replace；本次两份 SOP 与三张参考图均已本地保存，但备份同步未完成。

## Task Summary

**全局 SOP 参考**：[风格库](/Users/caishilin/.csl-agent-kit/sops/design/global-image-style.md) 新增三款已选风格和参考 PNG；分享封面 SOP 添加参考入口。配置备份尚未同步。

**Seahorse 分享封面**：[素材目录](../../docs/assets/) 采用第 3 款纸感插画，保留 PNG、导出 JPEG、同步 SVG 包装和素材状态说明；GitHub 已更新为对应 JPEG。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | A | 复用已选图片，不重新生成；现有风格库追加条目并保留原图。 | SVG 为位图包装，不是分层设计源文件。 |
| 稳定性 | A | 旧素材已备份，上传图与远程下载散列相同。 | 第三方分享缓存未验证。 |
| 完整性 | B | 参考图与 SOP、本地封面和远程封面均已更新。 | restore-cli 备份和状态检查失败，T1 同步条件尚未满足。 |

## Block

Reason: 用户级 SOP 的配置同步失败：backup 为 UNSUPPORTED_SOURCE_TYPE，status 为 MIRROR_LAYOUT_MISMATCH。本地两份 SOP 和三张参考 PNG 尚未确认进入有效备份。

Unblock when: restore-cli 能正常处理当前配置与镜像，重新执行 dry-run、backup、status 成功，且核对本次五个文件在备份中与本地一致；不擅自修改存储配置或删除运行时 socket。

## Result

- T2: 本地PNG与第3款候选相同；GitHub og:image、twitter:image 均指向 ec5f5853-5e23-462d-b78f-b74970099d03；下载JPEG与上传副本字节一致，散列74dba3e14bced2e3293a682aa368d2f5b7d427735105254bd32cbd3f2c93efa3。verification.json与remote-verification.json记录。
