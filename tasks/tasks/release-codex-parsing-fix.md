# 提交本地改动并发布解析修复补丁版本

| Field | Value |
| --- | --- |
| Status | Completed (2026-11-10 18:05) |
| Artifacts | [Artifacts](../artifacts/release-codex-parsing-fix/) |
| Kind | Task |

## Target
- [x] T1: 提交当前本地改动及补丁版本元数据，保留版本与提交范围的可核对记录
- [x] T2: 构建并验证补丁发布产物，发布 GitHub Release 并更新和验证 Sparkle 更新源

## Scope

提交用户要求的全部现有本地改动，包括本次排查、修复、审查和项目记忆记录；发布 1.15.1 (16) 的 GitHub 安装包及 Sparkle 更新。不扩展修复图片生成、登录或第三方依赖，不覆盖本机已安装应用。

## Plan

1. 独立审查发布版本、资产、公开更新源与可访问验证证据。
2. 最终核验后提交并推送发布记录，保持本地改动已提交。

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

### 003 — 用户确认具体远程发布

已创建本地发布提交 612d937，包含当时全部 18 个待提交文件；确认前工作区干净。前台展示版本、提交、资产大小和 SHA256，以及推送 tag、创建 Release、下载验证再推送 main 的完整动作。用户回复 yes，明确接受 Apple Development、get-task-allow、未公证、依赖漏洞及未运行测试等限制，并确认本次不发布失效登录下的 npm wrapper。继续以 612d937 为不可变发布标签提交。等待期间后台新增了项目记忆记录，两份文件仅含已披露发布背景，将在完成记录提交时一并纳入；不改变已核验 DMG 或发布元数据。当前远端不存在 v1.15.1 Release，尚未执行远程写入。

### 004 — GitHub 安装包已发布并独立校验

已创建 annotated tag v1.15.1 指向 612d937，并成功推送；远端 tag 对象 6f31a36c6993c822776f0c7a659ba50f1a142041。通过 gh release create --verify-tag 上传 DMG 与 .sha256，稳定 Release 地址为 https://github.com/SSBun/Seahorse/releases/tag/v1.15.1，API 确认非 draft、非 prerelease。随后从 GitHub 独立下载两个资产至 /tmp/seahorse-1.15.1-remote-verification，确认 DMG 大小 84,158,101 字节、SHA256 b736913f257e66f985280763b29ed823fc31776ac601b36ff554f592d8c46349 与发布校验文件及本地归档一致。两个公开资产 URL 的 HTTP 状态均为 200。此前尚未推送 main；现已满足公开 Sparkle 更新项的前提。

### 005 — 公开 Sparkle 更新源核验完成

验证远端资产后已推送 main 至 612d937。GitHub Pages 工作流 42795412524 成功。无缓存抓取公开 appcast，首项为 1.15.1 (16)、最低 macOS 15.2、arm64，URL 和 84,158,101 字节长度正确；公开 XML 与仓库 docs/appcast.xml 逐字节一致，SHA256 221e1825724ffe5ff93a9f501dfb67aaec5d507e30db551c4f06f78f604e45d2。使用公开 feed 中的签名对独立下载 DMG 验证通过。GitHub API 解引用 annotated tag 与 main 同为 612d937b78303a92a1b9f8d4bcc84b507decccc2，Release 为稳定非草稿。标签触发的另一构建工作流状态为 cancelled；本次 Release 来源于本地已验签的安装包，资产未被覆盖。

本次没有发布 npm，用户已接受登录失效的边界；没有运行测试套件、真实 AI 请求、安装应用或执行 Sparkle 客户端升级。发布说明已明确签名、公证及依赖漏洞限制。验证证据见 [远端核验](../artifacts/release-codex-parsing-fix/evidence/remote-release-verification.json) 和 [抓取的公开更新源](../artifacts/release-codex-parsing-fix/evidence/public-appcast.xml)。

## Result

T1：全部初始本地改动和 1.15.1 (16) 元数据已纳入 612d937，原解析修复为 95eaa89；等待期间新增的记忆及发布记录纳入后续 bookkeeping 提交，不改变 tag 或安装包。Xcode、npm manifest/lockfile、CHANGELOG 与 appcast 一致。用户明确确认完整资产及动作后才进行远端写入。
T2：GitHub 稳定 Release v1.15.1 已发布；资产独立下载后摘要和长度与本地一致，公开 DMG 和校验文件均为 HTTP 200。资产验证后才推送 main 发布 appcast；Pages 成功，公开 XML 与本地一致，远端 DMG 的 EdDSA 签名通过验证。详见本地和远端 evidence。签名、公证、测试和 npm 等限制已获明确接受，未宣称已验证真实 AI 服务或客户端升级。
- T1: 612d937 提交初始全部18个文件并同步版本 1.15.1 (16)，tag包含95eaa89解析修复；生命周期及后台记忆通过后续记录提交纳入
- T2: GitHub Release v1.15.1稳定公开；远端资产84,158,101 bytes及SHA256与本地一致、HTTP200；公开Sparkle首项1.15.1(16)逐字节匹配且远端EdDSA验证通过。见local/remote-release-verification.json；开发签名等限制已明确接受
- Review gate: Passed — 独立只读 Reviewer eb292758-69b4-4dd7-9101-935fbcfc55b5 无发现及无Target阻断风险；round-01已保存；主Agent复核18个初始文件清单与后续记录提交，并完成快照、提交祖先、公开feed及Release资产新鲜度核验
## Task Summary

**Xcode 应用版本**：[/Users/caishilin/Desktop/personal/Seahorse/Seahorse.xcodeproj](/Users/caishilin/Desktop/personal/Seahorse/Seahorse.xcodeproj) 将 Debug 与 Release 更新为 1.15.1，构建号递增至 16。

**npm 安装入口元数据**：[/Users/caishilin/Desktop/personal/Seahorse/package.json](/Users/caishilin/Desktop/personal/Seahorse/package.json) 与 lockfile 同步为 1.15.1；登录失效，未发布 registry。

**更新日志**：[/Users/caishilin/Desktop/personal/Seahorse/CHANGELOG.md](/Users/caishilin/Desktop/personal/Seahorse/CHANGELOG.md) 增加所选 Provider 解析修复说明。

**Sparkle 更新源**：[/Users/caishilin/Desktop/personal/Seahorse/docs](/Users/caishilin/Desktop/personal/Seahorse/docs) 更新签名 appcast 为 1.15.1 (16)，随 GitHub Release 资产校验后公开。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 复用现有打包、签名和 Pages 发布流程，未新增发布基础设施或扩大功能修复 | 未发现范围内不必要变更 |
| 稳定性 | A | Release 构建、DMG 及挂载包、签名、公钥匹配、远端独立下载与公开 feed 校验通过 | 已接受开发签名、get-task-allow、未公证及已知依赖漏洞；未运行测试套件或真实 AI/客户端升级 |
| 完整性 | A | 已提交初始全部改动并公开 GitHub 1.15.1 和对应 Sparkle 更新，版本与摘要一致 | npm 因登录 E401 未发布，用户已接受；最后生命周期记录将在终验后追加提交 |

## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 公开应用安装包和更新源发布，需独立核对资产、版本及已接受边界
- Snapshot: snapshot:tasks/artifacts/release-codex-parsing-fix/evidence/5a9a069053149d3c718be9bf81c5907060fb8acf1fb291f072bd9f8b8e955e01.json#5a9a069053149d3c718be9bf81c5907060fb8acf1fb291f072bd9f8b8e955e01
- Evidence: Execution Log 001-005、Result、local-release-verification.json、remote-release-verification.json及public-appcast.xml；真实命令验证远端下载摘要、公开feed和签名
- Task fingerprint: 6dacf39925b2422370b47513b0eba0492c8bec84562f261f6ae080ea9bdd885c

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/release-codex-parsing-fix/reviews/round-01.md) | snapshot:tasks/artifacts/release-codex-parsing-fix/evidence/5a9a069053149d3c718be9bf81c5907060fb8acf1fb291f072bd9f8b8e955e01.json#5a9a069053149d3c718be9bf81c5907060fb8acf1fb291f072bd9f8b8e955e01 | no blocking findings | 68ec59029d2aba57c7eb0ccf19b49b4fef0a8eb8a04eb27c1554becac8a353f8 |

## Verification

- Passed: check-evidence确认12个文件快照及独立审查报告未漂移；终验公开feed仍逐字节匹配，稳定Release仍仅有已核对2个资产、DMG摘要与长度不变；tag包含95eaa89且HEAD包含发布提交612d937。后续仅提交生命周期/审查记录及后台记忆并推送main，不改变已发布资产和元数据；已接受的签名、公证、依赖、测试及npm限制不变。
