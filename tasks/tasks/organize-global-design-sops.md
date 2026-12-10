# 整理全局设计SOP并新增About页GitHub推广组件规范

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-10 11:55) |
| Artifacts | [Artifacts](../artifacts/organize-global-design-sops/) |
| Kind | Task |

## Scope

仅整理用户级视觉设计 SOP；保留工程、代码风格、资源加载规范原位，不移动内置 SOP，不修改 Seahorse 产品实现。

## Plan

1. 已完成三份设计 SOP 及关联 references 迁入全局 design。
2. 已完成 About GitHub / Star 规范与用户原始截图归档，检查发现、匹配、链接与文件身份。
3. 待既有 Restore 同步器支持配置源后重新 dry-run、backup、status，核对本次 23 个文件与旧路径删除，再刷新证据和完成门禁。

## Decisions

用户已确认完整 Task Target。设计类范围为 apple-app-icon-workflow、marine-app-icon-family、global-image-style；macOS SwiftUI/AppKit 架构、工程与代码规范不属于此次视觉设计分类。三个关联 references 目录一并移动，保留相对目录结构。新 SOP 根据用户截图和当前 AboutSettingsView 源码编写；默认两段属于同一个仓库链接，不执行自动加星。

## Execution Log

### 001 — 本地整理及验证

三份 SOP 与关联素材共 21 个文件迁入 ~/.csl-agent-kit/sops/design，逐文件 SHA-256 与移动前一致，旧路径均不存在。新增 about-github-star-promotion.md 与用户截图原始副本。design 共 23 文件，所有本地 Markdown 链接存在。真实 loadSops 发现四份 SOP 的新路径，About GitHub Star 典型英文请求候选匹配通过。证据见 ../artifacts/organize-global-design-sops/evidence/moves.json 与 design-manifest.json。未运行单元测试、应用构建或 GUI 验证，未修改应用。

### 002 — 同步阻塞

restore-cli 不在当前 PATH，mise 报该工具未激活。找到 /Users/caishilin/Desktop/personal/restore/package.json 声明的现有 dist/index.js 后调用相同 CLI 参数 --non-interactive backup --dry-run。目的地为既有 iCloud RestoreBackup，但 dry-run 以 exit 13 报 UNSUPPORTED_SOURCE_TYPE，具体源 csl-agent-kit:configuration。预检未通过，未执行实际 backup，不改配置，不使用 --replace。23 个 design 文件及旧路径删除未核实同步。

## Task Summary

**全局设计 SOP**：[design](/Users/caishilin/.csl-agent-kit/sops/design/) 集中三份既有设计 SOP 及参考资料，并新增 About 页 GitHub / Star 分段组件规范和原始截图。文件本地可发现、相对链接有效；配置存储同步受现有 Restore 源类型错误阻塞。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 使用已有嵌套扫描及同级 references 结构，无运行时修改或新依赖。 | 未知其他消费者中的固定旧路径未作全机扫描；本次 SOP 内引用均有效。 |
| 稳定性 | A | 21 个迁移文件逐字节一致，真实扫描和候选匹配成功，全部本地 Markdown 链接有效。 | 新会话实际注入未观察；当前加载函数返回新路径。 |
| 完整性 | B | 本地全部交付文件已落盘，design-manifest.json 记录 23 个文件身份。 | 必需的存储同步失败，T2 尚不能完成。 |

## Block

Reason: Restore dry-run 报 UNSUPPORTED_SOURCE_TYPE: csl-agent-kit:configuration（exit 13），本次全局 SOP 尚未确认同步。

Unblock when: 既有 Restore CLI 能接受当前 csl-agent-kit:configuration 源，使用原配置成功完成 dry-run、backup、status，并核实全部 design 文件与旧路径删除无剩余差异。

## Target
- [x] T1: 全局design目录集中保存现有设计类用户SOP，保留内容和有效资源引用，能够被嵌套发现。
- [ ] T2: 新增以Seahorse截图为参考的About页GitHub与Star分段推广组件设计SOP，明确视觉、交互、适配和验收规范，并同步全局SOP存储。

## Result

- T1: 21个既有SOP及参考文件移动前后SHA256一致，旧路径不存在；全部本地链接有效；真实loadSops发现四份design下SOP。见moves.json与design-manifest.json。
