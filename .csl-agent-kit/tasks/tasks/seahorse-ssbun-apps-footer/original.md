# 接入 Seahorse 首页的 SSBun Apps 标志链接

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-11 16:04) |
| Kind | Task |
| Parent | ssbun-apps-brand-integration |

## Target
- [x] T1: 已确认的 Seahorse 深海首页页脚显示完整柔光包子标志，键盘和触屏均可操作，链接指向 https://apps.ssbun.com/，页面仍可离线审阅。

## Execution Log

### 001 — 接入页脚主标志链接

在用户确认的深海新版首页替换原目录占位。将获选的包子轮廓、暖冷渐变与完整字标作为可点击的内嵌 SVG，沿用现有导航和焦点样式。Chromium 在 320–1440 px 核对字标边界、链接区域和无横向溢出，窄屏点击及键盘 Tab、Enter 均激活正确 URL，离线审阅无外部资源请求。目标域名的 HTTPS 探测在建立 TLS 时失败，无法验证远端页面。

## Task Summary

**Seahorse 深海新版首页** [本地首页](../artifacts/seahorse-website-content-review/discussions/seahorse-content-review.html)的页脚使用获选的 SSBun Apps 图文标志链接应用目录。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 单页原生链接及 SVG，页面继续自包含。 | 仅页脚入口。 |
| 稳定性 | A | Chromium 核对宽窄布局、真实激活事件与可见键盘焦点。 | 目标站 TLS 连接未建立。 |
| 完整性 | S | 获选标志、完整字标和指定域名已接入。 | 只验证确认的本地页面。 |

## Result

- T1: Chromium 在 320–1440 px 显示完整 SVG 字标和至少 44 px 的链接区域，键盘焦点可见，Enter 和窄屏点击均指向 https://apps.ssbun.com/，自包含 HTML 无远程依赖。远程 TLS 探测未成功。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 局部更新本地首页的品牌入口。
- Snapshot: sha256:bce50e876f31d068e1fe3d23865b9b7bf3c42a32285ba63d4ff4512f52b0e7b3 tasks/artifacts/seahorse-website-content-review/discussions/seahorse-content-review.html
- Evidence: 执行日志 001，五种宽度的实际边界、点击及键盘激活和目视检查。
- Result clarity: 页面与链接目标均由用户确认。
- Bounded impact: 仅更改本地深海首页页脚。
- Low risk: 原生 HTML 链接，无外部资源或部署变更。
- Sufficient verification: Chromium 查看选定图标、焦点、链接目标和布局。
- Task fingerprint: dbb845eb24ba5519d684f3aeeb24b3c1075abb3277c74164c90c2846026d7ca3

## Verification

- Passed: 核对最终 HTML 摘要且 git diff --check 通过，未运行应用测试。
