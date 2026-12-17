# 恢复 Seahorse 的本机构建与运行

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-12 13:57) |
| Kind | Task |

## Target
- [x] T1: 本机按项目锁文件中的指纹启用 EquatableMacros，原有宏的信任记录保留。
- [x] T2: venom-cli build --run --debug 通过宏校验，完成 Seahorse Debug 构建并启动。

## Execution Log

### 001 — 恢复本机构建

用户报告 `venom-cli build --run --debug` 因宏信任校验退出 65。用 `venom-cli build --scheme Seahorse` 复现同一信息。确认仓库锁文件、干净的 Equatable checkout 和 CI 指纹一致，本机此前没有对应记录。向本机 SwiftPM 信任表添加该提交的单项授权后，原命令构建、签名并启动成功，停止验证用日志监听后退出 0，应用持续运行。

## Task Summary

**本机 SwiftPM** 在用户级宏信任记录中启用锁定提交的 `EquatableMacros`，供正常的 Xcode 本机构建加载。

## Self Assessment

| 维度 | 评级 | 根据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 单一 SwiftPM 条目恢复原命令，保留前七条记录。 | 修改作用于当前用户；同一指纹的宏也可在其其他项目中使用。 |
| 稳定性 | A | 复现原错误，常规命令构建和启动通过，并核对锁文件与签名构建产物路径。 | 更换依赖提交后，SwiftPM 会按新指纹重新请求确认。 |
| 完整性 | S | 已核对工程目标、进程、完成退出码及监听清理。 | 只执行本机构建和启动，未运行单元测试。 |

## Result

- T1: 本机 SwiftPM 宏信任记录加入 EquatableMacros 指纹 597c2bb34af0c51331eb3b5e705f942d8ee20daa。锁文件与干净 checkout 一致，写后读取确认原 7 条记录全部保留，新增正好一条。
- T2: 使用 Venom CLI 2.4.1 重跑原命令，Seahorse 和 My Mac (arm64) 与报错一致。收到 Build succeeded、链接产物启动、日志监听开始；停止本次监听后命令退出 0，Seahorse 进程继续运行。未运行单元测试。

## Block

- Reason: 当前会话缺少可启动全新只读子代理的工具。修复及原命令验证已完成，独立审查待执行。
- Unblock when: 可启动具备实际只读限制的全新 Reviewer，并向其提供锁文件、授权记录与构建证据。
- Review gate: Required — 该条目涉及本机编译期执行信任，需独立只读审查。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Stale
- Reason: 修改当前用户的 SwiftPM 编译期宏信任设置，允许 Xcode 执行一个固定提交的宏。
- Snapshot: external:swiftpm-macros.json#22d10033ea130cd939d240a97df65f33aa0cf7317eb0af0f738cd0a7057d8306
- Evidence: 任务 Result T1–T2。核对锁文件、干净 checkout、原条目保留与构建启动结果。
- Task fingerprint: 3794d89b28f75b7d1ed22af73e7018e6eaa5c2137bce387dc1c0ee5f1cc5476e
