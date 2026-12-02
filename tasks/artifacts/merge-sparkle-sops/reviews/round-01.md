# Review round 01

- Schema: task-review-report/v1
- Task: merge-sparkle-sops
- Round: 01
- Snapshot: external-sop-manifest:7b76777f0e43d3732d510e6de3a02c745227a7bee76c9c9d5ca4b6a7b2d1e459
- Task fingerprint: d8c75fd7416d65ab8da05ca5fbea0efe71a218e8e61536928e82112095863f4e
- Outcome: no blocking findings
- Mode: independent subagent
- Run: 7169b241-9e61-4045-9a04-57116974fcdd

## Reviewer feedback

## Review

**Review mode**：independent subagent，独立只读审查。

**Reviewed scope / snapshot**：先完整读取两份原文临时副本及合并产物，再读取相邻公证 SOP、Task Result／Execution Log 和 manifest。审查对应声明的快照 `external-sop-manifest:7b76777f0e43d3732d510e6de3a02c745227a7bee76c9c9d5ca4b6a7b2d1e459`；未独立重算快照或文件 SHA-256。

**Findings**：No issues found.

对照原文，合并产物保留了本次要求的关键约束：

- 第 4 节保留 SPM、依赖版本锁定、macOS 平台过滤、Sandbox 专项要求，以及启动时初始化的长生命周期 `SPUStandardUpdaterController`。
- 第 2、5 节保留 HTTPS、密钥连续性、私钥保护、最终归档字节一致性，并明确区分 Apple 代码签名、公证／Gatekeeper 与 Sparkle EdDSA。
- 第 6 节保留具体远程动作授权、tag → 已验证资产 → feed 顺序、全部资产独立下载、摘要与长度比较、公开 URL 验证及远端归档验签。
- 第 7–9 节保留 A → B 实际安装并重启验收、失败停止及恢复授权、稳定资产不可静默覆盖，以及未验证内容不得报告通过。
- 开发签名受限发布与测试授权的调整符合本次明确边界，没有将限制接受延伸至未来版本，也没有把未执行测试写成通过。

**Unverified risks**

- **T1**：未独立重算原文及产物 hash，因此不能证明所读文件与 manifest 逐字节绑定。内容审查未发现阻断问题；主 Agent 仍需执行约定的最终 hash 比较，匹配后此限制不阻断 T1。
- **T2**：未亲自运行发现脚本、YAML 解析或 `restore-cli`，也未取得这些命令的原始输出。已独立读取源端与 iCloud 镜像文本，未见内容差异，并搜索确认两端仅有新 Sparkle 文件。现有证据未形成阻断 T2 的具体问题，但不能据此宣称独立验证了同步命令或字节一致性。

**Checks performed**

- 实读并对照两份原文与新 SOP 全文。
- 实读源端及 iCloud 镜像中的新 SOP、相邻公证 SOP。
- 搜索活动用户 SOP 和 `agent-sops` 包内的两个旧名称，均无匹配。
- 在源端与镜像目录查找 Sparkle 文件，均仅返回 `sparkle2-macos.md`。
- 未执行 shell、测试、发布、安装、编辑或任务状态变更。

**Author evidence examined**

已读取 Task 的 Result、Execution Log、Review Assessment，以及 `sop-merge-verification.json`。其中记录了 YAML／发现检查、旧引用搜索、同步 dry-run／backup／status、字节比较和删除状态；这些命令结果属于作者证据，未作为本人复跑结果。

**Coverage limits**

没有相邻公证 SOP 的修改前副本，因此只能确认当前两处引用正确，不能独立证明该文件恰好只改了两处。未审查历史任务或记忆引用，也未验证实际 App、真实发布或客户端升级；这些均不属于本次文档合并审查范围。本审查仅反馈，不授予完成批准。