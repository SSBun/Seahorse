# 复查并加速书签元数据解析

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 11:44) |
| Artifacts | [Artifacts](../artifacts/speed-up-bookmark-metadata-parsing/) |
| Kind | Task |

## Target
- [x] T1: 追踪 Seahorse 的书签元数据解析入口，分别量化网页请求、从 HTML 提取元数据以及 AI 补全的耗时，确认瓶颈。
- [x] T2: 对相同的代表性 HTML，在同等构建和缓存条件下比较现有版与优化版，从 HTML 提取元数据的耗时降至原来的 1/100 或更低，并核对字段与现有回退行为。
- [x] T3: 通过应用的书签解析入口验证优化生效，并报告端到端的实际加速比。

## Plan

1. 复查手动抓取、批量与自动补全的实际入口，记录各阶段和既有字段优先级。
2. 使用同一份 HTML 的 Release 优化编译基准核对字段、回退与提速。对照原有和新版 HTTP 后处理，区分解析、下载和 AI 服务等待。
3. 构建 macOS 应用，用隔离资料库核对抓取入口和输出，保存可复算的证据。

## Execution Log

### 001 — 确认优化目标并识别重复遍历

用户确认 100 倍针对从 HTML 提取元数据，端到端另行实测。`OpenGraphService` 是手动抓取、手动 AI 解析及自动补全共用的元数据入口。旧版按字段和回退重新搜索整个 HTML。手动 AI 解析先用另一份请求抓取正文，再并行读取元数据、尝试 favicon 和请求模型。自动补全先读取缺失元数据，再按设置进入 AI 阶段。

### 002 — 改为集中扫描头部

同一次扫描收集 Open Graph、Twitter、页面标题和图标声明，保留字段优先级、原始内容字符串及 URL 解析。显式头部结束后停止读取，支持省略头部的页面。扫描识别不同属性顺序及单双引号，跳过注释、原始脚本、样式和模板内容。基准使用同一机器采集的今日热榜、GitHub、Apple、shadcn/ui 和 Example Domain HTML。

### 003 — 最终构建及分段对照

Swift 6 同进程优化编译对照中，五站的提速中位数为 298.59 倍，最低 shadcn/ui 为 90.15 倍。五份实际 HTML 的元数据完全一致，另核对属性顺序、注释和脚本排除、标题和图标回退及相对链接。今日热榜从 193.57 ms 降到 6.59 µs。固定 80 ms HTTP 等待下，实际元数据入口总耗时从 236.26 ms 降到 87.18 ms，HTTP 请求本身约 84–87 ms。使用真实应用书签会话及固定 250 ms 等待的本地 AI 响应，完整流程从 598.37 ms 降到 427.82 ms，AI 阶段约 257–267 ms。真实模型推理未计时。

macOS Debug arm64 构建成功。隔离资料库用 Add Bookmark → Fetch Info 拉取同份 HTML，界面填入标题和简介，保存的书签包含预期站点图标与元数据。今日热榜仍无声明海报。iOS 16.0 目标相关源码类型检查通过。未运行项目测试套件。详见[测量证据](../artifacts/speed-up-bookmark-metadata-parsing/evidence/measurements.json)。

## Task Summary

**书签元数据解析**。[服务目录](../../Seahorse/Services)。用一次 UTF-8 扫描提取声明元数据，替换旧版按字段在整份 HTML 上运行正则的做法。抓取服务继续通过现有入口供各调用方使用。

## Self Assessment

| 维度 | 等级 | 依据和证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | A | 使用同步的无状态扫描器与系统字节搜索，接入现有元数据服务，未增依赖或缓存。 | 扫描器处理有限的元数据声明和头部规则。 |
| 稳定性 | A | 五站输出相同，另核对属性变体、正文排除和回退。macOS 构建、隔离界面保存和 iOS 目标类型检查通过。 | 动态生成的元数据、其他编码和异常 HTML 未系统性实测。 |
| 完整性 | A | 代表性网页的本地解析提速中位数超 100 倍；抓取入口与应用会话做了分段端到端对照。 | 单站提速不同，shadcn/ui 为 90 倍。AI 时间来自固定延时本地服务，真实模型耗时未计量。 |

## Result

- T1: 分段对照显示旧版各字段重复扫描整份 HTML。今日热榜样本 HTTP 84–87 ms，解码加解析 153.23→0.54 ms。应用会话本地 AgentService 替身 257–267 ms。运行证据和自动补全入口见 Execution Log 001、003 与 measurements.json。
- T2: 同进程同优化级别的九组线程 CPU 采样，五站提速比的中位数 298.59 倍，单页 90.15–29,368.68 倍。五份实际网页结果逐字段相同，五组特制 HTML 覆盖了原优先级、回退和乱序属性，全部得到预期值。
- T3: macOS Debug 构建通过。实际添加界面的 Fetch Info 与保存步骤验证标题、简介、图标及缺失海报状态。实际服务 fetchMetadata 的固定 HTTP 对照总耗时 236.26→87.18 ms（2.71 倍），链接应用会话及固定延时 AI 的总耗时 598.37→427.82 ms（1.40 倍）。
- Review gate: Passed — 当前快照的独立审查无发现。父会话核对两份源码、五份证据及审查报告快照，复算站点和整段链路数据，与逐条 Result 一致。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 核心抓取入口引入自定义字节扫描器，涉及非规范 HTML、字段优先级、回退及可复算的性能验收。
- Snapshot: snapshot:tasks/artifacts/speed-up-bookmark-metadata-parsing/evidence/e94625024dbecf3b0f0c5074f4e50e1d965a797640b519ed982eb020ca3f27c3.json#e94625024dbecf3b0f0c5074f4e50e1d965a797640b519ed982eb020ca3f27c3
- Evidence: Result T1–T3 及 measurements.json（含实际 HTML、HTTP、应用会话和界面记录的观测）。
- Task fingerprint: 395c8b82732a19132ff9542ef8fa6051d6f6230fb3dcd720125e980e8fce780f

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/speed-up-bookmark-metadata-parsing/reviews/round-01.md) | snapshot:tasks/artifacts/speed-up-bookmark-metadata-parsing/evidence/e94625024dbecf3b0f0c5074f4e50e1d965a797640b519ed982eb020ca3f27c3.json#e94625024dbecf3b0f0c5074f4e50e1d965a797640b519ed982eb020ca3f27c3 | no blocking findings | 56328abe4cc594eff6690802d9e5194d8e5abfcfad1a42dce707f7b78b722105 |

## Verification

- Passed: 复算五份 HTML 的线程 CPU 时间中位数、分站提速、HTTP 及书签会话中位数；两份源码摘要与测量记录一致。核对 macOS 构建、相关 iOS 类型检查及隔离应用保存证据；独立报告与源码快照均通过一致性检查。五站等权中位数 298.59 倍，shadcn/ui 90.15 倍，线上 AI 未计时。
