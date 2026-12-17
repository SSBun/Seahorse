# 修复双复制本地图片时保存成文件名的问题

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-11 23:11) |
| Kind | Task |

## Target
- [x] T1: 连续两次复制同一个本地图片文件后，Seahorse 将图片内容保存到资料库，并显示为可打开的图片条目。

## Plan

1. 用同时提供文件 URL 和文件名的 macOS 剪贴板内容复现现有行为。
2. 在双复制入口识别本地图片文件，并沿用现有图片导入链路。
3. 构建 macOS 应用，在临时资料库验证双复制、持久化和详情打开。

## Execution Log

### 001 — 目标确认和剪贴板复现

用户确认修复双复制本地图片的入库行为。用独立 AppKit 剪贴板写入文件 URL 和文件名，验证旧路径读取到纯文件名，且该字符串无 URL scheme。同一剪贴板通过 AppKit 的文件 URL 读取接口可取回源文件。源码确认纯文本分支经 PasteHandler 创建笔记，而现有本地图片导入可保留原文件数据。

### 002 — 修复双复制分类和入库

CopyMonitor 优先读取单个受支持的本地图片文件 URL，比较完整 URL 来识别是否连续两次复制同一个文件。命中后调用 PasteHandler 既有的本地图片入库方法。文件格式由 ImageFileService 的同一套规则判断。

### 003 — 修复前后运行对照

用独立 AppKit 剪贴板和临时资料库触发实际双复制处理方法。修复前同一个 JPEG 被持久化成文件名笔记。修复后第一次复制没有新增项目，第二次新增一条图片记录，落盘 JPEG 与原文件逐字节一致，详情窗口加载到 320×200 图片。同名但路径不同的两张图未触发保存。非图片文件、纯文本、剪贴板图像数据及普通网址识别的基线和修复后观察一致。生产代码通过 macOS Debug 构建、Swift 语法和差异检查。没有发送实体键盘事件或运行项目测试套件。

## Task Summary

**剪贴板服务** [Services](../../Seahorse/Services) 现在把单个本地图片的文件 URL 作为双复制的识别依据，复用已有的图片导入和文件格式校验。

## Self Assessment

| 维度 | 等级 | 依据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 在 CopyMonitor 的识别入口处理文件 URL，沿用原有导入和持久化方法。 | 未发现范围内的额外抽象或依赖。 |
| 稳定性 | A | 修复前后用同一剪贴板内容和处理方法实测，核对入库文件、同名文件和原有四类输入。 | 隔离运行以独立剪贴板替代系统通用剪贴板，并直接触发复制处理。未发送 Finder 实体按键。 |
| 完整性 | S | 第二次复制新增一条图片记录，原文件字节正确落盘，原生详情窗口的图像加载回调成功。 | 行为证据来自独立应用和临时资料库。 |

## Result

- T1: 临时资料库中，修复前两次复制生成文件名笔记，修复后首次无项目、第二次生成一条图片记录。JSON 与磁盘文件匹配，JPEG 原始字节一致且详情窗口实际加载 320×200 图片。运行覆盖实际复制处理方法，输入来自独立 AppKit 剪贴板。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 剪贴板的单个本地图片文件识别有明确分支，沿用现有图片入库流程，前后运行对照覆盖目标和相邻回退。
- Snapshot: scoped-git-diff-sha256:c7ad23ac14c1151fcef66dd5b9e918440ae840bef54f41709c95b9d6d724d0e5
- Evidence: Execution Log 003、/tmp/seahorse-copy-probe.u5Ea5D/baseline-app-report.txt、fixed-detail-report.txt、product-build.log。
- Result clarity: 第二次复制同一个本地文件才产生一条可打开的图片，用户已确认。
- Bounded impact: 仅在双复制内容分类中提前识别单个受支持的文件 URL，并复用原有保存入口和格式校验。
- Low risk: 局部可回退，不涉及存储格式、标准剪贴板写入、全局监控配置和权限。
- Sufficient verification: macOS Debug 构建、Swift 语法和 Git 差异检查通过。修复前后独立 AppKit 剪贴板对照，实际落盘、原始字节、详情加载及邻近回退已核对。
- Task fingerprint: b69bc51d7dc28e71b325a5cf8831d2881d3355b8b47862b82cfa4c4aea8c1a5f

## Verification

- Passed: 最终源码差异哈希匹配。重复核对修复前后报告、探针与生产逻辑一致性、JPEG 字节、持久化 JSON 和详情加载回调，均通过。未发送 Finder 实体按键或运行项目测试套件。
