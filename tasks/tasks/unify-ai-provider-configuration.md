# 统一AI与图片生成Provider的添加配置和卡片展示

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-03 12:20) |
| Artifacts | [Artifacts](../artifacts/unify-ai-provider-configuration/) |
| Kind | Task |

## Scope

用户已确认AI和图片生成使用统一的“添加Provider→选择类型→配置面板→保存显示卡片”流程，并明确取消Codex专属入口与固定展开区域。保留已有登录和密钥；兼容API继续使用Keychain，Codex继续使用现有OAuth服务。用途各自选择当前Provider和模型；共享连接从一个用途移除不影响另一用途。保留已有设置分组、左对齐和窗口高度行为。此次不提交推送，不运行单元测试或项目测试套件。

## Plan

1. 实现、配置兼容与隔离界面检查已完成；不再重复已通过场景。
2. 对当前冻结源码做独立只读静态审查，不运行测试、额外构建或GUI。
3. 核对当前快照及审查结果，完成交付；此任务不提交推送。

## Execution Log

### 001 — 已确认方案与现有数据路径

用户两次确认统一流程，明确取消Codex专属选项。当前AISettings初始化强制插入Codex；图片Provider直接过滤Agent列表，且图片模型为全局字段。Agent服务与图片生成分别读取selectedAgentProvider和selectedImageProvider。改动由AISettings维护用途成员、选择、兼容迁移与密钥生命周期，配置弹窗仅管理草稿及显式连接动作；主页面复用卡片结构。当前工作区有前置设置分组和Swift6任务改动，保留这些内容。

### 002 — 构建与隔离界面阶段结果

两次macOS Debug构建通过，尚有已有警告；随后继续收紧卡片菜单和无障碍标签，最终构建待核对。使用独立Bundle ID、CFFIXED_USER_HOME和独立偏好域验证，复制的是本任务构建产物，资料库与真实账户配置分离，复制监控和自动解析关闭。空列表没有固定Codex；统一Add菜单可以打开Codex及图片API配置，取消不新增，空API key保存被拒绝。系统安全控件拒绝无头模拟键入，未改用物理输入；通过唯一占位Keychain条目验证现有API面板保存，未使用真实API密钥或调用生成接口。

旧格式示例连接经实际启动后在两区恢复为卡片，Agent模型保持gpt-4o-mini、图片模型恢复gpt-image-2。实际界面从AI区移除后，图片卡片、选择及示例Keychain条目仍保留，AI选择为空，见remove-one-purpose.json。隔离域仅复用本地Helper鉴权以只读查询状态/模型，没有连接或断开真实ChatGPT。Codex重新授权流程不执行，后续完成最终界面与持久化核对，再进入独立审查。

### 003 — 实际新增、模型隔离、移除与收敛

通过语义焦点与控件值写入成功填写占位密钥，不使用物理键盘。两区实际新增并保存卡片，模型与选择分别落盘；图片模型修改后Agent模型保留；移除共享用途不影响另一用途，最后移除清理示例密钥；重启仍为空。明暗外观截图已检查，隔离应用、偏好域及五个示例Keychain账号均已清理，见verification-notes.md及fixture-cleanup.json。

静态自查发现移除时把未确认连接视为断开、全局调整另一用途选择的问题，已移除该UI全局回退，存储仅按被移除用途回退至兼容API或空选择。实际断开仍按共享连接处理；没有自动选择未知连接状态的Codex。此修正Debug编译通过，不重跑整组GUI。

本轮没有运行单元测试或项目测试套件；用户询问为何进行大量单元测试，已澄清执行的是构建与GUI操作，同时承认验证轮次过多并停止重复。后续只进行独立静态审查与快照核对。真实OAuth重新登录、断开、联网目录和付费请求未验证，现有服务调用路径保持；不把隔离Helper的Unauthorized记为真实登录损坏或成功。

## Task Summary

**Provider 模型与偏好**：[Models](../../Seahorse/Models/)增加用途成员和独立图片模型，保留旧JSON默认语义，取消固定Codex注入，按用途保存、选择和移除连接。

**AI 设置界面**：[Settings](../../Seahorse/Views/Settings/)两区复用相同的添加菜单、卡片和配置面板。Codex登录及模型选择进入配置弹窗，保留搜索选择器；主页面不再展开Codex专属操作。

**请求配置**：[Services](../../Seahorse/Services/)明确处理未选择Provider，并按图片Provider读取对应模型；Agent继续读取独立选择。连接查询失败不被解释为已注销。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | A | 复用同一列表、编辑器与既有Keychain/OAuth服务，通过可选用途字段兼容旧数据；不新增网络协议或存储后端。 | 模型搜索器从原列表移至独立视图；开发过程验证轮次偏多，已收敛。 |
| 稳定性 | A | Debug构建、隔离GUI新增/保存/选择/移除/重启及明暗外观通过，旧格式共享示例保留独立模型；密钥生命周期和空选择的请求拒绝路径已核对。 | 真实OAuth和生成请求未执行；最后选择回退补丁经编译及静态检查，未重复GUI矩阵。 |
| 完整性 | A | Codex与API均进入统一添加与配置流程，图片区同样显示卡片且只提供支持的类型，现有配置兼容且没有固定Codex条目。 | Codex真实授权和联网模型目录未端到端验证；实现交付不包含提交、推送或发布。 |

## Target
- [x] T1: AI Provider与图片生成均通过添加入口打开对应Provider配置面板，配置完成后显示已添加Provider卡片，并保留现有可用配置与功能。

## Result

- T1: 两区复用统一Add菜单、卡片与配置sheet，Codex无固定专属区域；旧配置兼容、用途独立模型和选择、共享/最后移除、空列表重启及明暗外观已由隔离GUI和落盘数据核对。最终Debug编译成功，未执行单元测试或项目套件。Codex真实授权/模型目录及生成请求未端到端验证；最后未知连接回退补丁仅编译与静态核对。详见evidence/verification-notes.md。
- Review gate: Passed — 独立只读Reviewer round-01无finding；当前评估快照ecd1bcfdbf53fed8297c208438bda08b8d41fd9f18fd45800a020faee6277de4经主Agent分派前后check-evidence确认36文件无漂移，补核Reviewer哈希/结束复查限制。报告身份已核对，真实OAuth/生成及末次补丁GUI限制保留。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 统一UI同时改变用途成员、模型持久化、选择回退与Keychain条目生命周期，涉及旧配置兼容和共享Codex会话，需独立静态审查。
- Snapshot: snapshot:tasks/artifacts/unify-ai-provider-configuration/evidence/ecd1bcfdbf53fed8297c208438bda08b8d41fd9f18fd45800a020faee6277de4.json#ecd1bcfdbf53fed8297c208438bda08b8d41fd9f18fd45800a020faee6277de4
- Evidence: 当前Result T1、Self Assessment、verification-notes.md及其GUI/构建/清理记录；最后回退补丁静态核对并编译通过。
- Task fingerprint: ae55d81cc1eb686e2aded8bf015e69ec9d0a0acfac32449a16514544f870aac1

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/unify-ai-provider-configuration/reviews/round-01.md) | snapshot:tasks/artifacts/unify-ai-provider-configuration/evidence/ecd1bcfdbf53fed8297c208438bda08b8d41fd9f18fd45800a020faee6277de4.json#ecd1bcfdbf53fed8297c208438bda08b8d41fd9f18fd45800a020faee6277de4 | no blocking findings | d8675313d536302871bf31c5b8112339275436816283bc1ec6c5610faa7576f5 |

## Verification

- Passed: 当前36文件快照与报告一致。最终Debug编译、既有隔离GUI新增/保存/选择/移除/重启/明暗记录支持T1；末次选择回退补丁静态/编译通过。自评依据未变，示例账号和偏好已清理。0次单元/项目测试。真实OAuth/生成未端到端验证，未提交推送。
