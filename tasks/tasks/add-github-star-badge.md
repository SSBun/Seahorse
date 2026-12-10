# 关于页面增加 GitHub Star 引导徽章

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-09 00:09) |
| Artifacts | [Artifacts](../artifacts/add-github-star-badge/) |
| Kind | Task |

## Target
- [x] T1: 关于页面的简单GitHub链接改为与现有界面协调、明确引导用户为Seahorse点Star的徽章入口；点击仍打开原项目GitHub仓库，保留原生链接交互与可访问名称，兼容现有五语及深浅外观
- [x] T2: 提供一个可直接打开的单页HTML，并列展示四种简洁的GitHub Star入口设计，便于用户选方向

## Scope

只改关于页的GitHub入口及其本地化文案，保留更新菜单、版本和现有工作区改动。用户已选择四方案中的C：单行GitHub／Star分段徽章，避免重复显示项目名和外链箭头。保留原Link目标，不提交、推送或发布，不运行测试套件。

## Plan

1. 使用原生Link与bordered按钮样式承载徽章标签；补齐五语Star提示与辅助功能名称，删除该入口失效的旧文案。
2. 用户已选择C；将单行分段徽章应用到原生关于页，核查深浅外观、五语辅助名称和截获的原生Link目标。
3. 保留四方案HTML作为已交付设计参考，完成当前原生实现的自检、风险分级和最终验收。

## Decisions

用户已选C，采用紧凑单行分段徽章：左侧GitHub标志与名称，右侧灰色星标与Star。保留原生Link、系统语义颜色、辅助功能名称与原仓库目标，不引入请求或计数。GitHub图形使用本地模板SVG资源以适配深浅外观。

## Execution Log

### 001 — 用户确认与实现

用户确认完整目标与徽章方向。已保存AboutSettingsView和当前Localizable基线，只替换原Link标签并加原生bordered样式；保持目标https://github.com/SSBun/Seahorse。新增两组五语文案，移除该入口不再使用的旧项目链接文案；其他目录和既有修改保留。
### 002 — 改为先比较四种方向

原生Debug构建通过，关于页预览夹具已编译启动，但尚未完成其交互验收。用户提供新截图，要求简单美观并先交付四方案单页HTML。已暂停继续修改原生入口，生成designs/star-badge-options.html：四个相同关于页场景分别使用极简链接、细边胶囊、分段徽章和暖色标签，支持深浅外观和选择反馈。图标内嵌，其他图形为内联SVG，无运行时外部依赖；点击均指向原仓库。

### 003 — HTML对比页验收

Ego浏览器space11实际打开单文件页面，四方案和内嵌图标加载正常，所有CTA目标均为原仓库；已目视检查浅色和等待颜色过渡完成后的深色截图。选择B后aria-pressed和状态文字正确；390px宽时切为单列且无横向溢出。已恢复浅色和未选择状态，结果页交给用户保留。浏览器提示更新，本次未升级；只停止本任务创建的BadgePreview进程。

本轮未继续改原生设计。此前原生构建通过、文案对照确认只新增2键移除旧1键、其他翻译不变，但原生定稿与交互验收仍等待用户选方向，T1不勾选。未运行测试套件、未提交或发布。

### 004 — 用户选择C并落地

用户明确选择分段徽章C。已将原两行标签改为GitHub／Star单行分段，仅保留一个原生Link；使用模板SVG本地图形、6pt圆角、细描边及语义次级背景，保留五语辅助名称。删除上一版不再使用的Star on GitHub可见文案键，保留完整Star Seahorse on GitHub提示。当前进行原生构建与隔离预览，不触发真实更新检查或外部浏览器。

### 005 — C方案验收

当前build-c完整Debug构建通过，GitHubMark模板SVG资源加载正常。源码相同、只替换更新服务为内存夹具的600pt预览中，五语均为AXLink、enabled=true、约144.5×27pt，辅助名称匹配语言；实际触发Link后openURL拦截记录原仓库URL。已看浅深截图，GitHub图形和分段语义色正确，原版本菜单及状态声明保持。翻译基线对照除替换一个失效链接键为五语辅助键外全部一致；源码空白检查通过。预览已停止，未启动真实更新检查、打开外部浏览器或重启用户主应用，未运行测试套件。用户选定的C方向已实现，进入当前产物风险分级和最终验收。

## Task Summary

**原生关于页**：[Settings](../../Seahorse/Views/Settings) 将GitHub入口改为用户选择的C分段徽章，单行GitHub／Star、细描边与语义次级背景，保留原生Link、URL及更新菜单。

**图形资源**：[GitHubMark](../../Seahorse/Assets.xcassets/GitHubMark.imageset) 增加本地模板SVG，随系统前景色适配深浅外观。

**文案**：[Seahorse](../../Seahorse) 用五语Star辅助名称替代旧项目链接文案；清理上一版可见CTA键，其他已有翻译保持。

**设计对比页**：[Designs](../artifacts/add-github-star-badge/designs) 交付内嵌图标、无外部运行依赖的HTML，四种相同场景下的轻量入口支持深浅色和选择反馈，并保存浏览器截图及验证结果。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 一个原生Link标签和本地模板图形实现单行分段，无新业务状态、依赖或网络请求。 | HTML保留为已交付设计参考，不参与应用运行。 |
| 稳定性 | A | 当前构建、深浅图形、五语AXLink及实际openURL路由通过，其他关于内容和翻译基线一致。 | 更新服务在预览中是内存夹具；未完整操作系统键盘、VoiceOver或正式Settings scene。 |
| 完整性 | A | 四方案HTML及用户选择的C原生实现均已交付，观察条件有记录。 | 未重启主应用、打开真实外部浏览器或执行真实更新；不影响本轮标签与保留路由的验收。 |

## Result

- T1: 已应用用户选择C的GitHub/Star紧凑分段徽章。build-c通过；浅深截图已看；五语均AXLink且enabled，约144.5×27pt。实际openURL截获原仓库，其他关于内容和原有翻译对照一致。限制见evidence/verification.md。
- T2: 单文件HTML四方案已交付，浏览器验证深浅主题、四href/图标、选择反馈及390px无溢出，结果页保留；用户已选择C并完成原生落地。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 局部展示标签、模板图形和辅助文案调整，既有原生Link路由和业务状态不变；无现有独立审查义务。
- Snapshot: snapshot:tasks/artifacts/add-github-star-badge/evidence/4d435607238ee420859ba2652a64e093fe58195e9c5c44c8151ed3e7072f6fa8.json#4d435607238ee420859ba2652a64e093fe58195e9c5c44c8151ed3e7072f6fa8
- Evidence: evidence/verification.md、badge-verification.json、source-identities.json、build-c.log及designs/verification.json；Self Assessment已记录当前观察与限制。
- Result clarity: 用户明确选择已展示的C方案；原生截图证明同一GitHub/Star单行分段外观，AA五语和目标明确。
- Bounded impact: 变化仅About链接标签、本地模板SVG与对应文案；图标/版本/更新菜单及声明前缀逐字一致，只有一个原Link目的地，HTML不参与应用运行。
- Low risk: 纯展示修改，可逆；无权限、凭据、资料库、网络请求或新增状态，原仓库URL保持；其他翻译已逐项对照未改。
- Sufficient verification: 完整Debug构建通过；实际源视图安全预览的五语AXLink、浅深图形及Link触发openURL通过；基线对照和空白检查通过。真实更新服务与正式Scene未端到端运行，边界已披露。
- Task fingerprint: 9a4eef2f186acbae31be3ab8c66c3a64d4ff02831bec16146c5cdaa745b77356

## Verification

- Passed: 冻结33文件快照与当前产物对应；原生C截图、五语AX角色和截获URL已查，源绑定未改、无已知验收缺口；自评分级与最终观察一致，预览已停止，未运行测试套件或重启主应用。
