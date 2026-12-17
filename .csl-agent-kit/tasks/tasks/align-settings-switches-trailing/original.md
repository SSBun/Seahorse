# 统一设置面板开关右侧布局方案

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-08 22:46) |
| Artifacts | [Artifacts](../artifacts/align-settings-switches-trailing/) |
| Kind | Plan |

## Target
- [x] T1: macOS应用内switch样式控件统一为左侧标题与说明、右侧开关，在所属面板内容右缘对齐；覆盖设置全量及其他面板同类开关，五语长文案可正常换行
- [x] T2: 保留开关绑定、禁用和权限反馈、原生键盘及辅助功能行为，并验证相关设置页布局
- [x] T3: 本轮涉及的控件优先采用SwiftUI／AppKit内建原生控件，移除强制靠左的自定义开关样式，不自绘开关或扩大为无关页面重构
- [x] T4: 移除AI子选项左侧缩进，标题和说明统一左对齐；13个相关开关统一采用原生small控件尺寸，保留右侧对齐

## Scope

用户已确认实施方案，并补充本轮控件尽可能采用内建原生控件。实施范围为macOS设置页全部开关，并核查新增条目、详情、智能收藏等面板的同类控件。开关对齐所属卡片或面板的内容右缘，沿用现有内边距；复选框、分段选择、滑杆和下拉菜单保留各自交互，不机械转换为开关。不改业务绑定、持久化、权限请求及服务启停逻辑，不修改iOS。

## Decisions

采用“左侧文本、右侧原生开关”的统一设置行。标题和说明留在左侧自然换行，开关使用固定固有尺寸，采用系统原生的垂直对齐，同一卡片开关右边缘一致。复杂权限提示与依赖子选项放在该行下方；依赖子选项不缩进，通过条件显示表达依赖，标题／说明和其他设置项统一左边线。13个相关switch显式使用.controlSize(.small)，不对整个设置页施加controlSize，避免影响其他控件。优先用原生Toggle的switch样式，不增加设置配置层或重复的状态。

## Plan

1. 统一行结构与样式：检查并替换LeadingSettingsToggleStyle及SettingsView全局强制靠左设置，将分离的标题／说明与开关合并为统一行；先覆盖截图的启用复制检测和保存成功反馈，再覆盖高级页其他开关、基础页登录启动、自动列数、AI自动解析／新标签和MCP开关。
2. 处理复合项：自动列数的开关放在标题行右侧，关闭自动时手动列数选择另起一行；权限状态与授权按钮留在复制检测项下方左侧；AI依赖项展开后保持文本层级和右边缘对齐。保留禁用条件、onChange、权限提示与绑定。
3. 全应用核查：检查新增书签／图片／文本及详情中的收藏开关，核查智能收藏编辑器的默认Toggle呈现；只对实际switch控件按相同规则调整。复选框不在迁移范围。
4. 验证：macOS构建与静态绑定／回调对照；600 pt设置窗口、五语长说明、深浅外观，检查文字换行、开关不挤压和每卡右缘一致。以隔离偏好与内存资料库验证开关状态和依赖项；权限未授予／已授予和MCP重启中按可控状态验证，不为布局检查修改系统权限或启动真实服务。保留VoiceOver名称／提示及原生键盘操作。若涉及真实存储，必须在DataStorage初始化前核验StorageManager真实根目录，禁止仅以StoragePathManager.customPath作为隔离证据。

## Task Summary

**设置页**：[Settings](../../Seahorse/Views/Settings) 将9个开关改为原生switch与左侧标题／说明组合，删除LeadingSettingsToggleStyle及引用；自动列数的手动分段选择移到下一行，AI子项不再缩进，13个开关显式采用原生small尺寸，保留权限、通知与MCP回调。

**收藏开关**：[新增条目](../../Seahorse/Views/AddItems) 和[详情](../../Seahorse/Views/Previews) 为现有4个原生开关标签补充可用宽度及辅助名称，使其对齐所属内容右缘，保留原绑定和事件。

**验证材料**：[当前紧凑版证据](../artifacts/align-settings-switches-trailing/evidence/compact-revision) 保存本次8文件基线、仅13处small及一处缩进删除的差异、成功构建、五语15组合、4个其他面板与交互、受控权限／MCP禁用状态和截图。49次AX观察统一44×20 pt，AI标题与说明目视左对齐。旧目录的54×24材料仅是历史版本。使用独立偏好与内存资料库，存储根目录在视图初始化前核验。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 删除自定义ToggleStyle，直接使用原生Toggle／Picker；本次只补13处small并移除一处缩进，无缩放、自绘或新状态层。 | 保留现有卡片和其他未受影响布局。 |
| 稳定性 | A | 13个绑定、状态声明、权限条件与回调对照一致；实际Native AX切换、依赖展开、受控禁用检查通过，最终构建通过。 | 高级页复制监听用内存替身，未触发真实系统权限、通知授权、登录启动或MCP启停；键盘与VoiceOver未完整操作。 |
| 完整性 | A | 当前紧凑版设置9项五语15组合和其他4个开关，共49次AX观察均44×20 pt、右缘对齐；AI截图左边线一致，交互分支复跑通过。 | 正式Settings scene、VoiceOver与系统键盘未完整操作；独立审查因工具缺失仍阻塞。 |

## Execution Log

### 001 — 截图与实现核查

截图中开关独占左下行，右侧大量留白。代码确认SettingsView整体使用LeadingSettingsToggleStyle；该样式将switch和label固定为靠左紧凑组合。AdvancedSettingsView、BasicSettingsView和MCPSettingsSectionView的若干项还将标题说明与空标签Toggle放在外层VStack，因此只改样式仍不能让开关和标题处于同一行。当前设置实际可见的业务开关共9处：基础2、高级4、AI2、MCP1；自定义样式内部Toggle不另计。其他面板收藏采用原生switch，智能收藏使用默认Toggle，后续需按实际呈现核查。产品源码未修改，未构建或运行测试，本记录保持Pending供后续实施。

### 002 — 授权实施与原生约束

用户回复yes并要求所有控件尽可能采用内建原生控件，现按既有方案实施；不另建自绘开关或通用设置配置层。已激活原计划记录并绑定会话，工作区其他未提交任务保留。先保存本轮相关设置文件基线，验证仅使用独立偏好、内存资料库或经真实目录核验的隔离资料库，不操作真实系统权限或启动真实服务。

### 003 — 原生布局与全应用补核

设置9项使用内建Toggle(.switch)，合并左侧label标题和说明；删除LeadingSettingsToggleStyle。自动列数关闭时原生Picker独占下一行，AI依赖标签只缩进左侧。进一步对实际新增／详情视图检查，发现另外4个原生收藏开关的标签仍按内容收缩，开关未到右缘；保存这4文件修改前基线后，只补标签可用宽度和明确辅助名称。13个绑定、StateObject／AppStorage声明、权限disabled与通知／MCP回调保持，未自绘开关或修改业务逻辑。

### 004 — 最终验证

最终build-macos-03完整Debug构建通过。独立Bundle ID预览在视图初始化前核验真实StorageManager根目录，环境注入MockDatabase，偏好独立。基础和AI直接使用实际模块，高级页当前视图源码仅替换复制监听服务为内存模型，安全覆盖两种权限分支；MCP只改status测试禁用，不启停服务。

最终模块下设置600 pt、五语×三页15组合，9个开关均为原生54×24 pt，右缘一致；实际新增书签／图片／文本和详情的4个收藏开关也读取右缘并切换AX值通过。复制依赖、AI依赖、自动列数、权限不足保留值和MCP重启中禁用均通过受控检查；已看中文基础／AI／高级深浅、日语和韩语截图。verify-evidence记录13绑定一致、无旧样式引用、矩阵及回调检查零错误；源码空白检查通过。其他既有改动通过基线专属diff排除。未运行测试套件、未修改系统权限或启动真实服务、未重启用户主实例。完整边界见verification.md，等待独立审查。

### 005 — 审查能力缺失

已登记R2、Required并进入In Review，当前96文件快照check-evidence为verified。当前宿主暴露的工具列表没有subagent或subagents_enable，无法创建全新、只读Reviewer；MCP工具检索也未提供相应能力。没有实际启动子审查，没有审查报告或Passed。停止终态推进并保留当前产物，等待宿主恢复可调用的独立子代理能力。不得用作者自检替代或因工具缺失下调审查等级。

### 006 — 用户确认紧凑尺寸与统一左边线

用户根据新截图指出AI子选项标签缩进和开关偏大，确认去掉缩进并使用原生.controlSize(.small)。已保存compact-revision/before-source基线，13个相关Toggle分别设置small，仅作用于开关，不缩小其他控件；AI创建标签行的12 pt左边距已移除。该修正独立于仍缺少工具的强制审查，继续实施已授权的代码和构建验证，保留原有Required与Blocked审查义务，不声称任务完成。旧54×24尺寸证据为历史版本，不用于本次紧凑尺寸验收。

### 007 — 紧凑版验证通过

build-macos-small构建通过；当前设置五语15组合、其他4个面板共49次AX观察均为44×20 pt的原生AXSwitch，所有右缘符合所属面板。目视ai-small-aligned确认标题和说明统一左边线。逐字对照8文件修正前基线，差异仅13处controlSize(.small)及AI一处padding删除，绑定、状态、权限与回调均保持。

最初MCP采样模型为Stopped，未通过记录保留在initial-*。只将夹具切换改为确定性状态赋值并交叉读模型与新AX快照后，重新跑15组合和交互全部通过，生产禁用表达式未变。设置夹具模型恢复，预览进程均已停止；未运行测试套件或触发真实外部服务，没有重启用户主应用。当前证据以compact-revision/verification.md为准。必需独立审查仍受宿主工具缺失阻塞，没有伪造通过。

Blocked状态下Core拒绝创建正式snapshot（requires an active task），没有为绕过该限制而改变状态。当前102文件内容散列保存为compact-revision/content-manifest.json，明确只是恢复用散列清单，不能代替正式snapshot或独立审查；恢复条件已更新为工具可用后先创建当前版本正式快照。

## Block

- Reason: 当前会话缺少可调用的subagent／subagents_enable工具，无法执行Required的fresh只读独立审查；代码、构建和自检已完成，但审查未启动。
- Unblock when: 宿主恢复能创建fresh只读Reviewer的子代理工具；为当前compact-revision与相关源码生成新的正式快照，再执行独立审查、处理反馈并完成最终核验。旧33575a71快照不涵盖small修正，不得用于当前版本通过。

## Result

- T1: 当前compact-revision：设置9项五语15组合及其他4项，共49次AX观察均为44×20pt原生AXSwitch，所属面板右缘对齐；AI截图目视标题/说明左边线一致。旧54×24为历史证据。
- T2: 当前compact-revision：13绑定/状态声明及权限/通知/MCP回调静态对照一致；复制/AI依赖、自动列数、权限不足保留值、MCP禁用均通过受控检查。MCP已用确定性夹具模型Restarting与新AX enabled=false交叉确认；不宣称真实外部服务或完整键盘审计。
- T3: 当前compact-revision：13项显式原生small，未缩放/自绘；未对整个设置页设置controlSize，其他控件和业务绑定保持；当前Debug构建与verify-evidence通过。
- T4: compact-only.diff逐字检查差异仅13处controlSize(.small)与AI一处padding删除。ai-small-aligned.png已目视同一左边线，49次AX框44×20pt、右缘一致，安全交互全部通过。未重启用户主应用，Required独立审查仍因工具缺失阻塞。
- Review gate: Required — R2独立只读审查。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Stale
- Reason: 全局Toggle样式及13处跨页面布局迁移，涉及权限/通知/服务绑定与可访问语义，需要独立检查回归和覆盖边界。
- Snapshot: snapshot:tasks/artifacts/align-settings-switches-trailing/evidence/33575a71fec4b5e6c3db601a2e2c39d73f7caa8ffbd6da4e0899a9ca4803008e.json#33575a71fec4b5e6c3db601a2e2c39d73f7caa8ffbd6da4e0899a9ca4803008e
- Evidence: 当前Result、自评及verification.md；最终03构建、13绑定对照、五语15布局、其他4面板几何与AX切换、受控禁用/依赖检查，明确无真实权限/服务启停和完整键盘审计。
- Task fingerprint: 618f92f185569e9402cccee4bb591a4ea35c96c1753d49aca29e280540ed2134
