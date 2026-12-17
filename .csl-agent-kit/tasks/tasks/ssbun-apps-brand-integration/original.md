# 接入 SSBun Apps 品牌并建立家族设计规范

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-11 16:07) |
| Kind | Queue |

## Target
- [x] T1: Seahorse 深海新版首页使用获选的柔光包子和完整 SSBun Apps 字标作为 apps.ssbun.com 的页脚链接，桌面与移动端均可辨识和操作。
- [ ] T2: 在用户级 SOP 中集中收录 apps.ssbun.com 的品牌素材、应用家族参考及可复用的设计规则，并验证引用与配置同步。

## Scope

用户确认本地 Seahorse 深海新版首页及跨项目设计规范为交付范围。

## Plan

1. `seahorse-ssbun-apps-footer` 将获选标志接入新版首页页脚并验证链接交互。
2. `ssbun-apps-design-sop` 以已接入的标志、目录 Favicon 和现有海洋应用参考为基础，归档并同步规范。

## Execution Log

### 001 — 完成首页接入和本地设计规范

`seahorse-ssbun-apps-footer` 已完成。确保页脚使用的深色标志与规范里的深色 SVG 采用同一轮廓、渐变、褶皱和字标。`ssbun-apps-design-sop` 的本地规范及素材均已落盘并核对引用。

### 002 — 记录同步阻塞

设计规范任务的 iCloud 同步未完成。Restore 预检和状态的具体报错见该任务的执行日志 002，现有备份未被覆盖。

## Task Summary

本任务串联首页接入与跨项目规范两个交付，交付文件及本地验证见各子任务记录。

## Block

- Reason: `ssbun-apps-design-sop` 的配置同步被 Restore 的运行时套接字和镜像完整性检查阻塞。
- Unblock when: 该子任务的备份预检可以核对这次的 SOP 与六份素材，且完整同步后能验证镜像与本地一致。

## Children

1. [接入 Seahorse 首页的 SSBun Apps 标志链接](seahorse-ssbun-apps-footer.md)
2. [归档 SSBun Apps 跨项目设计规范与素材](ssbun-apps-design-sop.md)

## Result

- T1: 本地深海首页页脚采用与 SOP 一致的柔光包子横向标志，320–1440 px 核对布局及正确的鼠标和键盘激活 URL。
