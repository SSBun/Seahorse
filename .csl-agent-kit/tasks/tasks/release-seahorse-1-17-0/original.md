# 发布 Seahorse 1.17.0

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-12 22:43) |
| Artifacts | [Artifacts](../artifacts/release-seahorse-1-17-0/) |
| Kind | Task |

## Target
- [x] T1: 本地准备并核对 Seahorse 1.17.0（构建 18）安装包、校验文件、更新日志及 Sparkle 签名。
- [x] T2: 在 SSBun/Seahorse 发布稳定 GitHub Release v1.17.0，验证下载和摘要后公开 Sparkle 更新，远端版本、资产和签名一致。

## Plan

1. 从当前 main 的源码构建 Apple Silicon Release 安装包，核对包内应用与 Sparkle 签名。
2. 列出已验证资产、签名限制、远端命令和发布顺序，取得对本次公开发布的授权。
3. 推送标签并验证 GitHub 资产后提交和推送 Sparkle 更新源，再核对线上 feed。

## Execution Log

### 001 — 重试前核对

本地与 GitHub 最新稳定版本均为 1.16.0，构建 17。没有本地或远端 v1.17.0 标签及 Release。origin/main 为 d94213f，待发布源码主提交为 4c7878f。选择次版本 1.17.0 和构建号 18。仅有 Apple Development 签名身份，未发现 Developer ID Application；Keychain 中现有 Sparkle 公钥与应用内设置匹配。

### 002 — 本地候选准备

更新 Debug 和 Release 版本、更新日志及多语言的当前下载版本引用。使用从当前提交导出的临时源码，带相同版本和更新日志修改，运行现有打包脚本。日志位于 `/tmp/seahorse-release-1.17.0.bRebPq/packaging.log`。未创建标签或执行远端写入。

### 003 — 候选包验证完成

安装包的 Release 构建、挂载后版本和架构、内置 Node helper、代码签名、DMG 和 SHA-256 验证通过。以原有 Keychain 密钥生成 Sparkle 条目，实际 DMG 通过 Sparkle 验签及应用内公钥的独立校验。确认 Apple Development 签名携带 `get-task-allow=true`，未经公证且未验证启用 Gatekeeper 的首次启动。生产 npm 审计有 12 项，未执行测试套件。提交 `01053e7` 已创建。准备好的文件、摘要、限制和远端命令保存在[发布候选](../artifacts/release-seahorse-1-17-0/evidence/release-candidate.md)。待用户确认本次无公证的公开发布。

### 004 — 用户确认本次公开发布

用户在看到发布提交、待上传资产、签名和公证限制、生产依赖审计及具体远端动作后回复「yes」。复核候选 DMG、校验文件、发布说明和 appcast 的摘要均与候选记录一致。GitHub 仍无 v1.17.0 标签、Release 或对应的打包运行，远端 main 仍为 d94213f。继续执行已确认的发布顺序。

### 005 — GitHub Release 已公开

只推送了 annotated tag v1.17.0，远端标签对象为 6b6a163，解引用为批准的 01053e7。标签未触发发布工作流。使用 `gh release create --verify-tag` 创建了公开稳定 Release，API 回读两份资产的状态、大小和 SHA-256 都符合发布候选记录。启动公开下载复查，临时目录为 `/tmp/seahorse-release-1.17.0-verify.w2rFeZ`。默认分支和 Sparkle feed 尚待独立下载核验后更新。

### 006 — 公开资产独立下载核对

通过公开 HTTPS 下载两个文件，两个请求最终均返回 200。DMG 为 87,360,557 字节，SHA-256 为 `5247b57311fa18f08700e300fecac159c1f8e6e54d91f3f02b333d199ec49d33`。86 字节校验文件也与本地逐字节一致，`shasum -a 256 -c` 通过。核对预备 appcast 元数据后，单独创建更新源提交 `64ad9a6`，待推送 main 并验证 GitHub Pages。

### 007 — 公开更新源验证完成

推送 main 至 `64ad9a6`，Pages 运行 `48986813488` 成功。无缓存请求核对应用的主 feed 和自定义域名 feed，均与仓库完全一致。版本、构建号、架构、最低系统、下载地址和长度正确。实际下载的远端 DMG 通过 Sparkle 工具及应用内公钥的独立 Ed25519 验证。GitHub API 确认最新版为稳定公开的 v1.17.0，远端 tag 解引用正确且是 main 祖先。完整记录见[远端验证](../artifacts/release-seahorse-1-17-0/evidence/remote-verification.md)。

## Task Summary

**Seahorse 版本元数据** 在 [Xcode 工程](../../Seahorse.xcodeproj/) 更新版本至 1.17.0 和构建号 18，更新日志及下载文档同步。版本提交为 `01053e7`。

**GitHub Release 与 Sparkle** 发布稳定安装包及校验文件。在 [Sparkle feed](../../docs/appcast.xml) 更新 EdDSA 签名的版本条目，提交 `64ad9a6`。两个公开 URL 均已核对。

## Self Assessment

| 维度 | 评级 | 根据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | A | 复用现有签名、构建、打包和部署工具。标签与更新源两步提交，避免打包工作流重复发布。 | 本次发布走本机候选包流程。 |
| 稳定性 | A | 构建、签名、两份独立下载、两份公开 feed、实际 EdDSA 验签和分支关系均有结果。 | Apple Development、未公证、依赖审计和测试限制已披露并获当前发布授权。 |
| 完整性 | A | 稳定 Release 和应用更新源均已公开并核验。 | 未验证客户端实际安装升级，当前无独立 Reviewer 工具。 |

## Result

- T1: 候选 1.17.0 (18) 的 Release 构建、挂载、DMG 校验、arm64、应用及 helper 签名、归档 SHA-256、Sparkle 签名和应用公钥验签均通过。资产、摘要与签名限制见 evidence/release-candidate.md。
- T2: GitHub 最新稳定 v1.17.0，tag 指向 01053e7。两项公开资产独立下载均 HTTP 200，长度、SHA-256 和本地候选一致。main 更新源提交 64ad9a6，Pages 48986813488 成功。两域名 XML 字节一致，首项 1.17.0 (18)，arm64、macOS 15.2。应用内公钥实测通过远端 DMG 的 Ed25519 验签。

## Block

- Reason: GitHub Release 和 Sparkle 已公开且终验通过。当前会话缺少可启动全新只读 Reviewer 的工具，任务记录的独立审查尚未执行。
- Unblock when: 可启动具备实际只读限制的全新独立 Reviewer，访问已核对的发布快照和远端验证结果。
- Review gate: Required — 需要对公开发布资产、版本和更新签名的独立只读核对。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Stale
- Reason: 公开安装包和 Sparkle 更新涉及签名连续性、归档完整性和外部发布顺序。
- Snapshot: snapshot:tasks/artifacts/release-seahorse-1-17-0/evidence/37d4da4c07f3b9cecffaf9dcdeb69cbfdeead0b73f086b64176989bc30483fc3.json#37d4da4c07f3b9cecffaf9dcdeb69cbfdeead0b73f086b64176989bc30483fc3
- Evidence: Result T1/T2，release-candidate.md 与 remote-verification.md。
- Task fingerprint: 86168fde26e11105d900093398d6f9b6560b675aab32f7dded41fd8d6b67d6f4
