# 创建全局Apple应用图标制作SOP（macOS首版）

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 11:56) |
| Artifacts | [Artifacts](../artifacts/create-global-apple-app-icon-sop/) |
| Kind | Task |

## Target
- [x] T1: 创建跨项目的macOS/iOS应用图标生成与处理全局SOP，首版完整整理macOS流程、参数选择和验证方法，明确iOS待后续补充，并同步到已配置备份存储

## Scope

在用户级SOP目录创建apple-app-icon-workflow及必要参考文档；首版覆盖macOS应用图标与状态栏模板，iOS明确待补充。本次不修改Seahorse图标或运行时代码，不改通用create-app-icon及其他现有SOP，不生成新图，不运行测试套件、不提交推送。

## Plan

1. 核查现有SOP、已验证处理参数及Apple官方依据，明确平台和流程边界。
2. 编写全局SOP和可复用macOS处理参考，完成结构、链接、参数和示例语法检查。
3. 确认SOP可被运行时发现；执行既有存储dry-run、backup和status，核对本次文件一致性。

## Decisions

用户已确认SOP名称、全局作用域、macOS完整流程、状态栏和iOS待补充边界。认可864px主体＋80px留白作为同类栅格图标的起始方案，824＋100是传统比例参考，均不冒充最新Apple统一要求；Icon Composer另按未遮罩图层规则。

## Execution Log

### 001 — 能力和边界核查

读取agent-sops、存储契约、流程型示例及现有通用create-app-icon SOP。用户目录未发现同名SOP；该目录及现有发现脚本可用。restore-cli shim报未设置node版本，已用当前Node读取已安装22.22.2目录内的同一restore-cli入口，确认2.0.0可执行；不修改mise或存储配置。正文将只抽取可复用流程，原图具体裁剪和眼睛坐标标注为案例，不直接作为跨图通用参数。

### 002 — 全局SOP和参考文档交付

创建用户级apple-app-icon-workflow.md和references/apple-app-icon-workflow/macos-recipes.md。正文完整覆盖生成／加工分支、真实格式与alpha检查、传统PNG及Icon Composer路径、864＋80和824＋100的条件化选择、母版与10个macOS槽位、状态栏轮廓及18／36／54px模板、引用和分层验证、异常处理及完成清单。iOS仅保留待补充和不透明兼容性边界。参考文档记录已认可案例的裁剪、圆角和眼睛参数，提供可复用命令并明确绝对坐标不通用、普通圆角不等于官方连续曲率。

### 003 — 文档与发现检查

现有SOP加载器成功解析为user作用域且alwaysApply=false，五个典型英文生成、加工、macOS流程、状态栏和Icon Composer入口均匹配到新SOP；检查结果见discovery.json。相对链接、Markdown围栏、空白、留白公式和macOS尺寸表通过检查，全部bash示例通过bash -n。仅做命令语法检查，没有执行示例生成新图或重新构建应用。未修改现有通用SOP、Seahorse图标及应用代码。

### 004 — 同步失败与恢复

按已配置iCloud目标执行dry-run，确认两份新文档在计划内。首次标准backup返回BACKUP_FAILED/internal（20），status仍有差异；未将其记为同步成功。读取已安装CLI的异常捕获和同步实现以确认边界，使用相同配置、清单生成器和同步API增加阶段观测后成功，无配置变更或replaceLegacy。初次失败的底层原因未能确定，不将缺少code命令等未经证实因素记为根因。

随后重新执行标准CLI的backup和status（quiet/json只影响输出），两者均退出0；最终status于2026-12-08T03:55:06Z报告17个source、1410个file、drift=0。两份文档与既有iCloud镜像逐字节一致，mirror manifest的SHA-256也匹配，见final-backup.json、final-status.json和sync-verification.json。原始全局备份输出不作为SOP正文，必要检查证据保留在本任务目录。未修改备份配置、安装工具或改动mise设置。

## Task Summary

**全局Apple图标SOP**：[用户级SOP](/Users/caishilin/.csl-agent-kit/sops/) 新增apple-app-icon-workflow，指导macOS应用图标生成或原图加工、条件化参数选择、状态栏模板、资源接入和验证；iOS章节明确待后续补充。未改通用create-app-icon流程。

**macOS操作参考**：[SOP参考目录](/Users/caishilin/.csl-agent-kit/sops/references/apple-app-icon-workflow/) 新增macos-recipes.md，保存经认可案例及带适用条件的命令示例，补充alpha交集、合成模式和小尺寸检查要点；正文和参考已同步到既有iCloud镜像并核对内容身份。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 一个专用SOP和一个命令参考，无新Skill、Hook、运行时或工具依赖安装，未更改现有通用流程。 | 图像操作示例依赖已有ImageMagick，已说明可用性检查。 |
| 稳定性 | A | 真实加载器发现和五个入口匹配、链接和语法核对通过；保留授权边界，不把案例参数和普通圆角当官方要求；两份文档与镜像及manifest一致。 | 示例仅做语法检查，未在另一个项目执行；初次备份内部错误原因未知，后续相同实现及标准命令已成功。 |
| 完整性 | S | 已覆盖确认的macOS生成／处理、参数依据、状态栏、验证及iOS待补充；标准备份和状态成功，目标文件身份核对通过。 | iOS完整流程按本次明确范围留待后续；本次没有生成图片或运行应用检查。 |

## Result

- T1: 已创建用户级apple-app-icon-workflow及macos-recipes参考，完整覆盖确认的macOS生成/加工、864+80与824+100及Icon Composer区别、状态栏模板、接入验证与例外，iOS明确待补充。真实加载器发现及5个入口匹配、文档链接和命令语法检查通过。最终标准restore-cli backup/status均成功且drift=0，两文件与iCloud镜像及manifest哈希一致。未改Seahorse图标或运行时代码，未生成新图、运行应用构建或测试套件。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 新增两个范围明确的指导文档，无宿主规则、Hook或可执行运行时改动；参数有案例条件、官方/经验边界及明确验证限制，已完成结构与实际发现、同步检查。
- Snapshot: tasks/artifacts/create-global-apple-app-icon-sop/evidence/manifest.json
- Evidence: tasks/artifacts/create-global-apple-app-icon-sop/evidence/document-checks.json; tasks/artifacts/create-global-apple-app-icon-sop/evidence/discovery.json; tasks/artifacts/create-global-apple-app-icon-sop/evidence/sync-verification.json; tasks/artifacts/create-global-apple-app-icon-sop/evidence/final-status.json
- Result clarity: 用户确认新全局SOP名称和macOS首版/iOS待补充边界，实际正文与参考均逐项覆盖。
- Bounded impact: 仅用户级专用SOP及其参考，不修改通用create-app-icon、现有素材、执行工具或全局自动运行机制。
- Low risk: 有条件的视觉素材工作流文档，可单独修订，不扩大生成、覆盖、删除、发布或测试授权；不混用平台遮罩和透明规则。
- Sufficient verification: 真实发现和五个典型入口匹配、Markdown链接/围栏/空白/留白公式/尺寸表及所有bash示例语法检查通过；既有备份和状态成功，两个目标文件副本字节及manifest哈希一致。示例未实际生成新图已披露。
- Task fingerprint: fbd6036ec427f5abc905b2293700f16bbad2ed7a127006fddae2e275666527b8

## Verification

- Passed: 最终正文、参考和验证证据SHA-256逐项一致；再次核对两份iCloud副本未漂移，标准backup成功和status drift=0记录有效，自评与交付一致。
