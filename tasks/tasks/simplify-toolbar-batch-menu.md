# 调整批量解析菜单并移除移动端书签同步

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 14:51) |
| Artifacts | [Artifacts](../artifacts/simplify-toolbar-batch-menu/) |
| Kind | Task |

## Target
- [x] T1: 截图菜单首项显示批量解析并进入对应批量解析功能；删除同步移动端书签页菜单及其专属逻辑，保留其他功能。

## Scope

仅修改工具菜单、批量解析面板标题及对应翻译，移除移动端书签页独立同步用例。保留正常导出、备份共用的 HTML 书签页生成器及 Firebase 同步。不运行测试套件，不提交或推送。

## Plan

1. 追踪菜单、批量解析面板与同步调用链。
2. 完成局部改动，核对五语、专属同步残留和共享导出路径。
3. 构建 Debug，保存当前文件身份与检查结果后交付。

## Decisions

用户以 yes 确认完整目标。批量解析沿用既有面板与开始／暂停动作。HTML 生成器被 writeFullExport 调用，属于共享导出能力，保留；只移除 syncBookmarkIndexToBackupFolder 用例及相关状态、通知和入口。工作区原有多语言及其他任务改动不属于本轮。

## Execution Log

### 001 — 完成局部修改

已将首项和面板标题统一为批量解析，运行中显示对应状态，并同步五语。移除 ContentView 中专属 ExportImportManager 观察对象、菜单项、分隔线及桥接函数，移除服务中的同步状态和整个同步方法，以及四个专属翻译键。批量选择、开始、暂停及正常导出 HTML 的调用保持原样。首轮前台构建因命令60秒期限中止，已使用后台构建继续验证。

### 002 — 验证通过

macOS Seahorse scheme 的 Debug 完整构建通过，使用 CODE_SIGNING_ALLOWED=NO；存在既有资源符号及 AppIntents 警告。源码检查确认同步专属符号和四项译文无残留，两种菜单状态五语齐全；共享 writeFullExport 及之后的实现与 HEAD 逐字一致，面板仅修改一行标题，原开始／暂停动作保留。未运行测试套件，未启动应用实测菜单，不修改真实资料库，不提交或推送。

## Task Summary

**工具菜单**（[Seahorse](../../Seahorse)）：首项及运行状态改为批量解析，移除移动端书签同步菜单、观察状态与桥接调用。

**导出服务**（[Services](../../Seahorse/Services)）：删除移动端书签页独立同步方法及状态，正常导出和备份的 HTML 生成能力保留。

**批量解析面板与翻译**（[Seahorse](../../Seahorse)）：统一面板标题与五语菜单文案，删除四个专属同步翻译键；保留既有其他任务的翻译改动。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 仅改现有入口文案并删除独立同步用例，无新增抽象或依赖。 | HTML 生成器由正常导出共享，因此继续保留。 |
| 稳定性 | A | Debug 构建成功；共享导出实现逐字比较、开始暂停调用及源码残留检查通过，见 evidence/source-checks.json 与 build.log。 | 未实测菜单或执行真实备份；静态等价不代表全部运行场景验证。 |
| 完整性 | A | 首项、面板、运行状态五语及同步入口到服务完整清理；其余功能路径保留。 | 未运行 GUI 或测试套件，不对实际界面操作作已通过声明。 |

## Result

- T1: 首项及面板标题统一为批量解析，两种状态五语完整；同步菜单、独立状态、执行及通知方法和四项译文已移除。共享导出实现逐字一致，面板开始暂停动作保留。macOS Debug构建通过，未运行GUI或测试。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 已有菜单和面板局部更名与独立同步用例删除，不新增行为或数据契约。
- Snapshot: source-manifest-sha256:df92ad38ad25e3b5f4fd01d9450af924a811df67594c38a5f049dde5e9d7adc0
- Evidence: tasks/artifacts/simplify-toolbar-batch-menu/evidence/source-checks.json; tasks/artifacts/simplify-toolbar-batch-menu/evidence/build.log
- Result clarity: 用户确认菜单首项和删除的具体同步功能，范围明确。
- Bounded impact: 入口和专属服务唯一调用链已核对，共享导出和批量解析动作保持。
- Low risk: 可逆本地删除及文案更名，不删除用户文件，不改变备份格式或Firebase同步。
- Sufficient verification: 完整Debug构建成功，五语及同步残留检查、共享实现逐字比较和diff空白检查通过；GUI未实测。
- Task fingerprint: 8fbd9b0dd30c13ace71afaac726de0605a4802d08e2e71fb615986cfad555b0a

## Verification

- Passed: 复核四文件当前SHA256、构建成功标记及限定diff检查；与源码检查清单一致，未运行测试、提交或推送。
