# 移除赞助展示及 README SOP 赞助要求

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 15:51) |
| Artifacts | [Artifacts](../artifacts/remove-sponsorship-requirement/) |
| Kind | Task |

## Scope

用户已确认移除Seahorse十种README的Sponsor徽章、赞助说明及.github/FUNDING.yml账号配置，并从用户级README SOP删除赞助条目。GitHub当前SSBun没有已开通Sponsors，个人主页README也未发现赞助链接；不注销GitHub账号、不改收款或身份资料。保留Swift/MIT/CI徽章、原始展示图及其他开发者正在修改的设置与Swift迁移文件。此次不提交或推送项目改动；用户级SOP按既有规则同步到配置好的存储。

## Plan

1. 精准移除十语Sponsor入口/账号说明和Funding配置，保留CI解释。
2. 删除用户级README SOP中的赞助条目，执行restore-cli既有备份同步流程。
3. 核对当前文档无赞助入口、原图与其他徽章保持不变，记录同步结果与边界。

## Execution Log

### 001 — 确认范围与现场

用户已确认上述移除范围。当前工作区有其他Agent的设置页和Swift6迁移相关改动，本任务不覆盖、不提交这些文件。此前只读核对GitHub GraphQL返回SSBun hasSponsorsListing=false、sponsorsListing=null，个人主页SSBun/SSBun README没有赞助相关匹配，个人主页仓库没有Funding文件；因此本次移除的是Seahorse项目中的账号引用，而非注销已有收款账户。用户级README SOP现有条目为“社区、贡献、反馈及赞助入口按实际情况提供”，本次仅删去赞助项。

### 002 — 移除与同步已验证

十份README各移除Sponsor徽章及赞助专属章节，保留原有CI解释；删除仅含SSBun目标的.github/FUNDING.yml，并移除素材说明中的账号配置维护条目。当前十份文档均无Sponsor/GitHub Sponsors/#support残留，保留Swift/MIT/CI徽章与6个原有章节，本地链接全部存在。用户原始library.png摘要不变；本任务的12份项目文件差异仅为72行删除，限定范围空白检查通过。

用户级README SOP仅删除赞助项，并将版本更新为1.1、日期更新为2026-12-02。已执行restore-cli backup --dry-run、backup及status，确认目标仍为原配置iCloud RestoreBackup，未改配置或使用--replace；实际备份列出SOP修改，status返回Drift 0。进一步比较源SOP与镜像完整字节一致，SHA256为91a8a035d0039198244d2f59a6a4e29330270af9abb9bc4483fc54ffcfdae1d9，证据见 [SOP同步核对](../artifacts/remove-sponsorship-requirement/evidence/sop-sync.json)。GitHub GraphQL再次确认SSBun无已开通Sponsors。未构建或运行测试，未提交推送；既有历史审查证据与其他Agent的产品改动均未改写。

## Task Summary

**README 与赞助配置**：[英文入口](../../README.md)、[中文入口](../../README_ZH.md)、[翻译目录](../../docs/i18n/)移除赞助徽章和账号说明；[GitHub 配置目录](../../.github/)删除Funding文件；[素材说明](../../docs/assets/)移除赞助维护条目。

**用户级 README SOP**：[指南文件](/Users/caishilin/.csl-agent-kit/sops/github-readme-best-practices.md)删除赞助项，并同步到既有配置存储。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 精准删除原有赞助内容和单一账号配置，无新功能、规则分支或依赖；CI说明保留。 | 无已知不必要修改，历史审查证据保持原状。 |
| 稳定性 | A | 十语赞助残留/链接/章节与其他徽章检查通过，原图摘要不变；SOP源与镜像完整字节一致，restore状态Drift 0。 | 未运行应用构建或测试；项目变更尚未推送，不代表线上README已变更。 |
| 完整性 | S | 十语赞助入口与Funding均移除，用户SOP无赞助项且已同步；SSBun原本无已启用账户，无需注销。 | 不更改GitHub账号、收款资料或其他Agent的工作。 |

## Target
- [x] T1: 用户指定的赞助展示与配置已移除，README SOP不再要求默认添加赞助入口。

## Result

- T1: 十种README赞助徽章、赞助章节及Funding账号配置已删除，其他徽章/CI解释和原图保留；README SOP删除赞助项，实际备份包含修改且status Drift 0，源/镜像字节与SHA256一致。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 已确认的赞助内容删除及SOP一处可选条目删除，无新业务规则、运行时逻辑或远程账户变更。
- Snapshot: snapshot:tasks/artifacts/remove-sponsorship-requirement/evidence/5e694d9a2643414eed06de22a465f91972baba1013d92c34772dc69f56b2fedf.json#5e694d9a2643414eed06de22a465f91972baba1013d92c34772dc69f56b2fedf
- Evidence: Execution Log 001/002、Self Assessment及sop-sync.json；外部SOP源/镜像SHA256为91a8a035d0039198244d2f59a6a4e29330270af9abb9bc4483fc54ffcfdae1d9，主Agent已在最终门禁前复核。
- Result clarity: 用户明确确认移除十语Sponsor徽章/说明、单一SSBun Funding配置及README SOP赞助条目；未开通账户无需注销。
- Bounded impact: 项目12文件仅72行删除；用户SOP删除单一赞助条目并更新版本日期，保留其余流程。其他Agent的产品变更和历史证据未处理。
- Low risk: 可逆本地文档/配置删除，无GitHub账号注销、资金操作或Git推送；SOP同步使用现有私有配置存储，未改目标或使用replace。
- Sufficient verification: 十语赞助残留、其他徽章/CI解释、六章、本地链接、原图hash及差异空白检查通过；restore dry-run/backup/status成功，源与镜像完整字节一致且Drift 0。
- Task fingerprint: 08ef22e28921fa18e7b641d7c00c06eca0ddd4c1507fefefddda6e83b177c855

## Verification

- Passed: 当前13文件快照覆盖项目删除及同步证据，外部SOP实际源/镜像字节与记录hash再次一致，原始PNGhash不变。未提交推送或运行构建测试，当前线上项目README尚未同步。
