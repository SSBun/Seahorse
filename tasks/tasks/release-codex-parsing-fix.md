# 提交本地改动并发布解析修复补丁版本

| Field | Value |
| --- | --- |
| Status | In Progress (2026-11-10 17:44) |
| Artifacts | [Artifacts](../artifacts/release-codex-parsing-fix/) |
| Kind | Task |

## Target

- [ ] T1: 提交当前本地改动及补丁版本元数据，保留版本与提交范围的可核对记录
- [ ] T2: 构建并验证补丁发布产物，发布 GitHub Release 并更新和验证 Sparkle 更新源

## Scope

提交用户要求的全部现有本地改动，包括本次排查、修复、审查和项目记忆记录；发布 1.15.1 (16) 的 GitHub 安装包及 Sparkle 更新。不扩展修复图片生成、登录或第三方依赖，不覆盖本机已安装应用。

## Plan

1. 准备版本、Release App、DMG、校验及签名更新源。
2. 提交全部本地改动，列出具体远程动作和发布限制，取得必要确认。
3. 按 tag、GitHub Release、远端下载校验、main/Pages 的顺序发布并核验。
4. 完成独立审查和最终验证，提交任务记录。

## Decisions

Xcode App 的版本和构建号为主版本源：1.15.0 (15) → 1.15.1 (16)，同步 npm manifest/lockfile 和更新日志。GitHub 公开仓库 SSBun/Seahorse，默认分支 main，现有 origin 为 git@github.com:SSBun/Seahorse.git。继续采用现有打包和 Sparkle Keychain 流程。用户本轮没有授权测试套件，不执行测试；正式远程发布前披露此限制及开发签名/未公证状态。

## Execution Log

### 001 — 发布准备与能力检查

已检查待提交内容：项目记忆、三次诊断/修复的任务记录、解析修复快照与独立审查记录，以及当前发布记录，未发现凭据文件。上一代码修复提交 95eaa89 已存在。GitHub 当前账号 SSBun，公开最新版本 1.15.0；目标 1.15.1 尚未出现在 release 列表。已将 Debug/Release 版本改为 1.15.1 (16)，同步根 npm 元数据和 CHANGELOG。打包脚本已启动，日志 /tmp/seahorse-1.15.1-release-build.log。

本机有 Apple Development、无 Developer ID Application；正式发布前需明确接受未公证等限制。npm pack 和 publish dry-run 通过，wrapper 仅包含 README、install.js、package.json；npm whoami 返回 E401，故 npm 正式发布当前不可用，不影响 GitHub/Sparkle 准备。MCPHelper npm audit --omit=dev 当前报告 9 项（1 critical、5 high、3 moderate），尚未升级依赖；全量含开发依赖报告 15 项。记录事实，发布前披露，不把已有风险作为本次范围内的依赖升级授权。只读 git ls-remote 被提交保护拦截，未执行；远端核验改用 GitHub API。

### 002 — 安装包与更新签名验证完成

现有 create-dmg 脚本已成功完成 Release 构建和打包。最终 DMG 位于 dist/Seahorse-1.15.1_20261110_174915/Seahorse-1.15.1.dmg，84,158,101 字节，SHA256 b736913f257e66f985280763b29ed823fc31776ac601b36ff554f592d8c46349；hdiutil verify 通过。挂载归档核对 1.15.1 (16)、macOS 15.2、arm64 App/Node、Sparkle 框架、Helper 生产依赖及新解析入口均在包中，Helper JS 与本地构建逐字节一致。挂载包和目录包的 deep strict codesign 验证通过，签名为 Apple Development、get-task-allow=true，未公证。挂载已卸载。

已通过 generate-appcast.sh 更新 docs/appcast.xml，首项为 1.15.1 (16)，URL、长度和架构正确；Sparkle sign_update 验签通过，并用 Node 标准 crypto 对归档及 App 所带 SUPublicEDKey 独立执行 Ed25519 验证通过。保留现有 Sparkle 生成器的最近三项历史策略。详见 [本地发布验证](../artifacts/release-codex-parsing-fix/evidence/local-release-verification.json) 及 [发布说明](../artifacts/release-codex-parsing-fix/reports/release-notes.md)。

准备提交全部本地改动。尚未创建或推送 tag、创建远端 Release、公开新 feed 或发布 npm；下一步是列出具体发布动作及限制，取得用户决定。
