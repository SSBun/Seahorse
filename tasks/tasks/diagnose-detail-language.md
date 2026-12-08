# 排查详情页切换中文后仍显示英文

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 20:08) |
| Artifacts | [Artifacts](../artifacts/diagnose-detail-language/) |
| Kind | Task |

## Target
- [x] T1: 确认详情页系统文案仍显示英文的原因，区分界面文案与收藏内容，并报告证据与修复方向

## Scope

仅诊断详情页语言显示问题，不修改应用实现、用户语言偏好或运行实例；不运行测试套件。

## Plan

1. 核查截图中的固定界面词条、本地化资源及详情窗口入口。
2. 将截图绑定到实际运行实例及构建，确认是旧窗口语言未更新还是启动后依然错误。
3. 根据可复现链路报告根因及最小修复方向；当前不把假设当成已确认根因。

## Execution Log

### 001 — 已确认的资源和静态链路

截图中的Details、Notes、Metadata、Preview Image、Generate Cover及字段标签在当前xcstrings中均有简体中文译文。当前ItemDetailView固定标签使用本地化Text，metadataRow和ogpRow参数为LocalizedStringKey。SeahorseApp由LanguageManager的StateObject向item-detail场景注入locale，当前日期格式也使用locale。用户保存的书签标题、标签、笔记和网站描述不属于界面翻译，不应随应用语言自动改写。静态资源存在和入口接线不能证明截图对应运行产物已采用当前源码。

### 002 — 运行证据限制

观察时同时运行PID52814的临时性能构建和PID93897的DerivedData构建，窗口列表后者含中文主窗口和条目详情标题；不能将两个实例或当前偏好等同于截图对应状态。检查时持久化app_language为English、AppleLanguages为en，与用户截图描述的中文状态不一致，但不能据此否定用户操作或确定两个实例就是根因。临时构建资源中Details等中文译文正确。对93897详情窗口的AX读取被系统返回kAXErrorAPIDisabled，未读取其界面文字或注入的locale，没有提升权限或接管前台。需要确认截图是语言切换前已打开的旧窗口，还是重启后新开的详情窗口，再绑定实际实例复现。当前未确认底层根因，未修改应用。

### 003 — 代码诊断与对比复现

按用户要求继续代码排查，前述运行状态不明并不阻止静态和隔离诊断。LanguageManager为Published语言状态，App由StateObject持有并向item-detail注入locale；ItemDetailView的固定Text和元数据／OGP LocalizedStringKey均使用本地化入口。使用项目实际AppLanguage、LanguageManager、Localization及当前xcstrings建立独立bundle ID的隔离诊断，仅将原生主菜单更新副作用替换为空实现，保留相同独立Window与locale注入结构。完整资源时，语言从en更新为zh-Hans，Details、Notes、Metadata、Preview Image、Generate Cover全部渲染为中文，排除了当前代码遗漏译文或该窗口结构必然无法更新语言的假设。

### 004 — 资源缺失机制确认

本会话两次检查时PID93897仍在运行，但ps报告的DerivedData可执行文件、整个Seahorse.app、Info.plist和zh-Hans.lproj/Localizable.strings均已不存在；同一DerivedData里的新编译中文中间资源仍有正确译文。未删除真实Seahorse产物，无法认定是谁或哪个构建步骤清理。后续20:07:30检查该进程已退出，runtime-check.log如实保留当前结果，不能继续声称它此刻仍在运行。

在独立诊断中仅删除自己临时app内的五语lproj目录，随后切中文，日志仍为locale=zh-Hans，而同样五个Text标签均渲染为英文。与完整资源诊断的中文输出形成直接对照，证明资源缺失即使在locale正确时仍足以产生截图现象。代码和当前资源不是缺翻译或必须修改scene接线的证据；高置信诊断为运行中的构建产物资源被清理后发生英文回退。截图时的确切资源状态和清理来源无法回溯，未将复现等同于逐帧绑定原截图。未修改产品源码、真实偏好或资料库，未运行测试套件。隔离诊断自身启动后自动退出。

## Task Summary

无应用源码、工程配置或用户偏好变更。仅保存两组独立诊断日志和标签渲染图，以及代码诊断程序；正常资源组切换后中文，删除诊断自身资源组切换后英文。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 只读追踪现有链路并用隔离对照定位机制，没有为正常的语言接线增加补丁。 | 诊断隔离了原生菜单刷新，不验证菜单行为。 |
| 稳定性 | A | 使用真实语言模型、管理器、资源和原生窗口locale结构；完整／缺失资源两组输出形成直接因果对照。 | 无法回溯原截图时资源状态或确定实际清理者，最终结论明确限定证据范围。 |
| 完整性 | A | 区分界面与收藏内容，核查代码与编译资源，识别真实运行产物异常并复现相同显示机制，给出构建运行层面的恢复方向。 | 真实进程后续已退出，未重新启动用户应用验证恢复；不宣称已修复真实运行实例。 |

## Result

- T1: 当前代码的详情locale注入及本地化键完整；真实进程曾在原app及资源路径消失后继续运行。独立使用实际语言代码与资源复现：完整资源切中文显示中文，仅移除诊断自身翻译资源后locale仍zh-Hans但五个标签全部英文，定位资源缺失导致回退机制。原截图时资源状态及实际清理来源无法回溯，未声称恢复了用户实例。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 仅诊断与证据输出，没有修改应用实现、配置或真实用户数据。
- Snapshot: tasks/artifacts/diagnose-detail-language/evidence/manifest.json
- Evidence: tasks/tasks/diagnose-detail-language.md Execution Log 003/004; tasks/artifacts/diagnose-detail-language/evidence/scene-probe.log; tasks/artifacts/diagnose-detail-language/evidence/missing-resources/scene-probe.log
- Task fingerprint: b55aa069b70cb479570940bec87ee59d508d8d3c2ce51c30a0df6cc5060f4ff9

## Verification

- Passed: 两组均记录locale从en变zh-Hans，渲染图已分别目视确认中文和英文；诊断及当前检查源码哈希匹配。真实进程最后复查已退出，此限制保留。未运行测试套件或修改产品代码。
