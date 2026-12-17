# 在 Seahorse 首屏左上角添加 SSBun Apps 入口

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-11 16:37) |
| Kind | Task |

## Target
- [x] T1: 在本地深海首页截图标注的首屏左侧面板左上角新增可点击的 SSBun Apps 标志，和页脚共用标志并链接目录，保持宽窄布局及主要操作可用。

## Execution Log

### 001 — 按截图在首屏增加目录入口

将同一 SVG 标志用于首屏左侧面板左上角与页脚。首屏保留产品标题、下载和功能入口的阅读顺序，桌面产品文案继续贴底。Chromium 核对从 320 × 700 到 1920 × 1080 的七种视口，链接在面板内的左、上偏移均为 9 px，下载入口在首屏，桌面产品截图完整。窄屏点击及键盘激活均指向 `https://apps.ssbun.com/`。

### 002 — 移除首屏标志旁的箭头

按用户要求移除新添加的首屏箭头。Chromium 在 1440、390 和 320 px 确认标志仍链接应用目录，点击区域 47 px 高，页脚入口照常显示。

## Task Summary

**Seahorse 深海新版首页** [本地首页](../artifacts/seahorse-website-content-review/discussions/seahorse-content-review.html)在首屏左上角和页脚使用同一包子标志链接应用目录。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 两处原生链接引用同一内嵌 SVG 图形，页面仍自包含。 | 局部布局调整。 |
| 稳定性 | A | Chromium 测试不同视口，核对键盘焦点、Enter、点击和图形。 | 未在物理移动设备复测。 |
| 完整性 | S | 入口落在截图指定位置，名称和目标与页脚一致。 | 验证范围为本地首页。 |

## Result

- T1: Chromium 在 1440、390 与 320 px 显示左上角无箭头的 SSBun Apps 标志，链接目标与之前一致，点击区域 47 px，页面没有横向溢出。页脚继续显示共用标志。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 删除首屏标志旁的一处装饰。
- Snapshot: sha256:97de8cd5845f219b1bfe2a1f3073559a24e14d9d6d8ce41eb4b91b66d53e7e41 tasks/artifacts/seahorse-website-content-review/discussions/seahorse-content-review.html
- Evidence: 执行日志 002，Chromium 核对首屏与页脚 DOM 和布局。
- Result clarity: 移除用户刚讨论的首屏箭头。
- Bounded impact: 局部移除一个装饰元素。
- Low risk: 现有 SVG 和原生链接均保留。
- Sufficient verification: 核对三个视口的实际位置、点击区域及链接目标。
- Task fingerprint: b36bf3139867042cbe2c0e9c520d43be0e4284c2fcb9ae8bc1623e659a1749ce

## Verification

- Passed: HTML 摘要一致，git diff --check 通过，未运行应用测试。
