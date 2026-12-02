# 合并 Sparkle 2 集成与发布 SOP

| Field | Value |
| --- | --- |
| Status | Completed (2026-11-10 18:27) |
| Artifacts | [Artifacts](../artifacts/merge-sparkle-sops/) |
| Kind | Task |

## Target
- [x] T1: 将 Sparkle 2 集成及 GitHub 发布流程合并为唯一 SOP，保留现有安全要求与适用边界
- [x] T2: 更新相关活动引用，验证 SOP 可发现并同步至已配置存储

## Scope

只合并用户级 Sparkle 2 集成及 GitHub Release SOP，并更新活动 SOP 中的旧名引用；不修改 App、构建／发布脚本，不修改历史任务或记忆中的旧路径，不执行发布或安装。

## Plan

1. 合并要求并验证唯一发现入口与活动引用。
2. 同步用户 SOP 到现有存储，执行独立只读审查。
3. 核对最终文件与同步状态后完成。

## Execution Log

### 001 — 完成文档合并及同步

读取原集成和发布 SOP 后，新增用户级 sparkle2-macos.md，覆盖集成、已有实现的日常发布与真实双版本验收三种路径；合并重复前置检查、最终归档验证、tag/Release/feed 顺序、远端下载校验、公钥连续性、错误恢复和完成标准。明确区分 Apple 代码签名、公证/Gatekeeper 与 Sparkle EdDSA；保留受限签名发布须本次明确接受的边界，并遵守现有未授权不运行测试规则。更新 macos-packaging-notarization.md 两处活动引用，移除原两份 SOP。临时比较副本位于 /tmp/sparkle-sop-before-*.md，仅用于审查，不作为活动 SOP。

Ruby YAML.safe_load 验证 frontmatter 与必需字段，发现脚本只列出 sparkle2-macos；活动 SOP 及 agent-sops 包内无原名称引用。restore-cli backup --dry-run 确认 iCloud 原有目标并覆盖新文件、引用更新和两项删除，之后 backup 和 status 成功，状态显示 Already in sync。独立比较源端与镜像两份现存 SOP 的字节一致，两份旧 SOP 两端均已删除。原文主安全要求逐项对应新文档第2、4、5、6、7、8、9节，未进行实际发布、App改动或测试套件运行。

## Result

T1：唯一活动入口 /Users/caishilin/.csl-agent-kit/sops/sparkle2-macos.md，保留原集成与发布要求，增加清晰路径和三种签名/信任机制说明；两份旧文件不再存在。源文件hash和原文临时比较路径见 evidence/sop-merge-verification.json。
T2：活动引用指向新名称；发现脚本仅列出新 SOP，YAML可解析；按既定 restore-cli 流程完成 iCloud 同步，新文档和相邻引用文件逐字节一致，旧路径两端不存在，status显示已同步。
- T1: sparkle2-macos.md覆盖原集成和GitHub发布要求并删除原两份入口；保留公钥/签名/远端资产优先feed/双版本验收及恢复边界，见外部内容manifest
- T2: Ruby YAML检查、sop-summaries唯一入口、活动旧引用搜索通过；restore-cli dry-run/backup/status成功，源和iCloud两份新/更新文件逐字节一致，旧文件两端不存在
- Review gate: Passed — 独立Reviewer7169b241-9e61-4045-9a04-57116974fcdd完整对比原两文及合并文，无发现；round-01已保存。主Agent最终重算manifest及外部SOP哈希均匹配，源/镜像新文和引用文件字节一致，旧路径均不存在
## Task Summary

**用户级 Sparkle SOP**：[/Users/caishilin/.csl-agent-kit/sops](/Users/caishilin/.csl-agent-kit/sops) 合并为 sparkle2-macos.md 并移除原两份入口；更新公证 SOP 的相关引用，同步至既有 iCloud 存储。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 两份重叠流程合并为一个入口，按集成、发布、客户端验收分流 | 未增加运行时或发布基础设施 |
| 稳定性 | A | 原安全要求与新章节逐项核对，YAML/发现/活动引用与存储镜像检查通过 | 文档变更未执行真实发布或客户端升级，不能据此推断运行效果 |
| 完整性 | S | 唯一SOP、活动引用更新及已配置存储同步均有直接观察 | 历史任务与记忆保留原引用，不作追溯改写 |

## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 合并用户级发布流程，涉及签名、不可变资产和远程动作安全要求，需独立核对无遗漏
- Snapshot: external-sop-manifest:7b76777f0e43d3732d510e6de3a02c745227a7bee76c9c9d5ca4b6a7b2d1e459
- Evidence: Result及Execution Log001；tasks/artifacts/merge-sparkle-sops/evidence/sop-merge-verification.json记录用户级文件SHA256和删除状态；YAML/发现/引用/镜像同步验证
- Task fingerprint: d8c75fd7416d65ab8da05ca5fbea0efe71a218e8e61536928e82112095863f4e

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/merge-sparkle-sops/reviews/round-01.md) | external-sop-manifest:7b76777f0e43d3732d510e6de3a02c745227a7bee76c9c9d5ca4b6a7b2d1e459 | no blocking findings | fab3332ff6bea10692680c2d183994fdfdeb97b651598f192704c1f71cc7f604 |

## Verification

- Passed: 终验manifest和2个外部文件SHA256不变，新文/引用文件源与iCloud镜像逐字节一致，2旧路径两端不存在；审查报告完整性通过。restore status曾报MIRROR_LAYOUT_MISMATCH，重新dry-run/backup/status后成功且Already in sync，未改配置或用replace。YAML/唯一发现/活动旧引用检查通过；文档任务未运行测试或发布。
