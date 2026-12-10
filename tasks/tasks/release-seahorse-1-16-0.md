# 发布 Seahorse 1.16.0

| Field | Value |
| --- | --- |
| Status | In Progress (2026-12-10 14:10) |
| Kind | Task |

## Target

- [ ] T1: 从当前 main 准备 1.16.0（构建号 17），更新版本和发布说明，使用现有 Apple Development 签名生成并验证未公证的 macOS DMG。
- [ ] T2: 推送发布提交和 v1.16.0 标签，发布带 DMG 的公开 GitHub Release，并更新 Sparkle 2 feed。
- [ ] T3: 核对 GitHub 和 Sparkle 2 的公开版本、下载和产物一致性。

## Decisions

- 应用分发仅使用 GitHub Releases 与 Sparkle 2。移除根目录 npm 安装包，保留用于构建 MCP Helper 和 Raycast 扩展的 Node.js 项目。

- 用户确认采用无需付费 Apple 开发者账号的发布方式，接受未经 Apple 公证的 DMG。
