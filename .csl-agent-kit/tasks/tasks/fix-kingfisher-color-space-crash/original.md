# 修复图片颜色空间导致的 Kingfisher 崩溃

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 19:15) |
| Artifacts | [Artifacts](../artifacts/fix-kingfisher-color-space-crash/) |
| Kind | Task |

## Target
- [x] T1: 修复日志所示 Kingfisher 图片上下文创建失败导致的崩溃，保留正常图片展示行为，并完成构建及适当的非测试验证

## Scope

优先升级至 Kingfisher 最新稳定版；仅在升级仍不能修复时增加最小防护。不运行单元测试或项目测试套件，不提交、推送或发布。不覆盖工作区既有应用及本地化改动。

## Plan

1. 对照实际崩溃栈、依赖锁文件与上游实现定位原因。
2. 更新 Kingfisher 版本约束及锁文件，保留其他依赖版本。
3. 完成 Debug 构建和独立图片解码复现验证，记录结果及限制。

## Decisions

用户已确认优先升级 Kingfisher 的完整修复范围。

## Execution Log

### 001 — 崩溃定位及上游核对

当前锁文件为 Kingfisher 8.6.2，GitHub 最新稳定版为 8.17.1。实际 2026-12-07 崩溃报告显示磁盘缓存读取时经 decoded(scale:) 进入 GraphicsContext.current 并触发 assertionFailure。8.17.1 的 makeContext 在源颜色空间创建失败时回退至 device RGB，直接覆盖日志所示失败路径。既有 DerivedData checkout 与锁文件不保证一致，因此后续构建将核对实际解析版本。工作区有大量既有改动，仅修改本任务所需依赖配置。

### 002 — 升级与行为验证

工程和锁文件均更新为8.17.1，Xcode实际解析版本一致，其他依赖未变。Debug构建成功。同一Lab图片在8.6.2 GraphicsContext触发相同第51行断言，8.17.1正常输出。链接本次Debug Kingfisher产物的独立诊断中，Lab、RGB、灰度及16位灰度透明图片均通过直接解码和临时磁盘缓存后台解码；尺寸一致，RGBA最大差0。没有获取原始触发图片，也未启动最终应用作端到端验证。未运行测试套件或执行Git提交推送。

## Task Summary

**图片加载依赖**：[Xcode工程](../../Seahorse.xcodeproj/) 将Kingfisher最低版本提高至8.17.1，同步锁定该版本和上游commit，使用上游RGB回退修复磁盘缓存后台解码的颜色空间崩溃；其他依赖和应用源代码未变。

**验证材料**：[任务验证](../artifacts/fix-kingfisher-color-space-crash/) 保存新旧版本对比复现、实际构建产物的解码和临时缓存诊断，以及构建日志和验证限制。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 直接采用现有依赖上游修复，仅改两个配置文件，无自定义防护层。 | 上游仍保留所有上下文均失败时的断言，不涉及所有潜在图片错误。 |
| 稳定性 | A | Debug构建通过；新旧Lab对比定位同一断言，四类图片实际库解码及磁盘后台解码尺寸和RGBA一致。 | 未获得原始图片、未操作最终GUI，不能证明完整资料库的所有图片均通过。 |
| 完整性 | A | 最新稳定版升级、正常图片行为验证、构建和限制记录均已完成。 | 没有端到端GUI验证；不影响已确认的相同颜色空间失败路径验证。 |

## Result

- T1: Kingfisher已升级并解析为8.17.1，Debug构建成功；同一Lab图片8.6.2崩溃、8.17.1成功；实际库四类图片直接及磁盘后台解码尺寸一致且RGBA最大差0。见tasks/artifacts/fix-kingfisher-color-space-crash/verification.md。未取得原始触发图片或验证GUI，未运行测试套件。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 采用上游稳定版已有颜色空间回退修复，仅改依赖约束和锁文件，已完成同一故障对比及实际库验证，无应用逻辑变动。
- Snapshot: tasks/artifacts/fix-kingfisher-color-space-crash/evidence/manifest.json
- Evidence: tasks/artifacts/fix-kingfisher-color-space-crash/verification.md
- Result clarity: 修复颜色空间上下文失败，保留正常解码行为；升级方案和边界已经用户确认。
- Bounded impact: 同一主版本Kingfisher升级，实际入口为磁盘缓存backgroundDecode；产品修改局限两个依赖配置文件，其他依赖保持不变。
- Low risk: 无资料库格式、写盘逻辑、权限或外部发布变动，依赖版本变动可回退；普通及特殊图片解码有直接证据。
- Sufficient verification: Debug完整构建、新旧Lab故障对比、实际Kingfisher产物四类图片及缓存路径和RGBA对比均通过；原始图片未知和GUI未测已披露。
- Task fingerprint: 0b3ad5d22ddf321255c8894a807b216edd54359ad4f72849210cdbe1c9414fe6

## Verification

- Passed: 最终SHA-256清单逐项匹配，工程语法与差异空白检查通过，锁文件仅Kingfisher改变，构建成功及最新解码记录有效。
