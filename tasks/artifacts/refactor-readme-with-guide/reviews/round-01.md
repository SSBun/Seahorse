# Review round 01

- Schema: task-review-report/v1
- Task: refactor-readme-with-guide
- Round: 01
- Snapshot: snapshot:tasks/artifacts/refactor-readme-with-guide/evidence/99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb.json#99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb
- Task fingerprint: 2fc3f86aadc40a8bda5b1c5630dc88cbf6e942ae068617bee0d9b8819b0eb34e
- Outcome: findings
- Mode: independent subagent
- Run: a49bddab-0d46-49ac-bf73-adf01aefbf34

## Reviewer feedback

## Review mode

R2 task-review，只读独立审查。先对照用户授权、README SOP 与实际交付，再阅读作者证据。未创建任务、修改文件、委派、构建或运行测试。

## Reviewed scope与snapshot

审查对象为 `refactor-readme-with-guide` 的十份 README 与 `docs/assets/*`，并抽查支撑安装、开发、权限及版本说明的源码和配置。既有产品改动不归入本任务。

指定 snapshot：

`snapshot:tasks/artifacts/refactor-readme-with-guide/evidence/99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb.json#99749aec8026212de40c751a5d24eb76ae9ca2793509a15d54415dd6b5e735eb`

已读取清单；交付文件覆盖与指定范围一致，十份 README 的清单哈希与作者 `readme-checks.json` 记录一致。受只读工具能力限制，未独立重新计算文件 SHA-256，因此不能把记录之间的一致性表述为当前文件字节身份已独立验证。

## Findings

**TR-1 · P2 · 首次启用双复制采集的步骤顺序与实际权限流程不符**

- **位置**：[README.md:27](/Users/caishilin/Desktop/personal/Seahorse/README.md:27)、[README_ZH.md:27](/Users/caishilin/Desktop/personal/Seahorse/README_ZH.md:27)，其余八种语言对应的安装步骤 3 同样如此。
- **证据**：文档让用户先开启复制检测，再授予辅助功能权限。但 [AdvancedSettingsView.swift:44](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Views/Settings/AdvancedSettingsView.swift:44) 在没有权限时禁用检测开关。应用启动会调用监控；缺少权限时，[CopyMonitor.swift:109](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Services/CopyMonitor.swift:109) 将 `isEnabled` 设为 `false`。随后授予权限，[CopyMonitor.swift:89](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Services/CopyMonitor.swift:89) 只有在 `isEnabled` 仍为真时才自动开始监控。
- **影响**：首次安装且未授权的用户无法执行文档中的第一个动作；授权后若直接尝试双复制，检测仍可能关闭，无法得到预期保存结果。该问题来自本次重写的快速开始说明，不要求修改既有产品行为。
- **最小修复**：十种语言统一改成“先授予辅助功能权限，再返回设置 → 高级，确认开启复制检测，随后双复制相同内容”。明确授权后需要检查开关状态。

未确认其他有实际影响的问题。

## Unverified risks（是否阻止Target）

- **当前版本截图缺失**：已有真实截图经过安全裁剪，但版本无法追溯。不能证明满足 SOP 的“与当前交付版本对应”要求。该限制已在 README、素材说明和验证记录披露；按本任务允许如实披露无法完成项的 Target，不单独构成阻断。
- **Social preview 未配置**：已交付封面，未修改远程设置，状态明确为待配置。符合授权边界，不阻止本任务 Target，也不能据此声称全套 SOP 已完成。
- **应用安装、构建及运行未验证**：源码与既有发布记录支持主要静态事实；不证明本次安装、AI 或恢复流程实测成功。作者没有作出相反承诺，不新增阻断。
- **翻译自然度与 GitHub 已发布页面**：未做母语审校；本地浏览器证据不能替代已推送 GitHub 页面验证。均已披露，不单独阻止 Target。

TR-1 涉及 T1 的首次使用准确性，应修正文案后复核；其严重度为 P2。

## Checks performed

- 全文阅读十种语言 README，核对六章、五组功能、系统和架构要求、版本、安装步骤、AI 数据说明、导出要求、开发命令及许可证说明，未发现实质翻译缺项或相互矛盾。
- 人工核对语言导航、图片与主要文档相对路径；根目录与嵌套翻译目录的路径层级正确。
- 对照工程配置核实 macOS 15.2，对照 `package.json` 核实 `UNLICENSED`，对照更新日志核实主要功能。
- 抽查 helper 的构建脚本、依赖声明和开发路径查找逻辑；未执行命令。
- 目视检查 Logo、安全裁剪截图、分享封面，以及英文浅色、中文深色预览。未发现可见敏感信息或明显品牌不一致。
- 读取根 README 实际工作区差异和文档目录变更清单，未将既有产品改动纳入 finding。

## Author evidence examined

已阅读：

- `tasks/tasks/refactor-readme-with-guide.md`
- `reports/verification.md`
- 指定 snapshot 清单
- `evidence/readme-checks.json`
- `evidence/browser-checks.json`
- `evidence/mobile-checks.json`
- `evidence/en-light.png`、`evidence/zh-CN-dark.png`
- 既有 `local-release-verification.json`，作为 arm64 发布包说明的间接依据

桌面检测最初的 `quickStart: false` 与报告披露一致；后续十语言记录为 `quickStartTarget: true`。这些记录支持作者所述检查范围，但仅证明本地近似呈现的检查声明，不能证明已发布页面的锚点交互。

## Coverage limits

未访问远程仓库设置或现场核验最新 Release、外部链接响应及分享元数据；未重新计算哈希、运行浏览器检查、安装应用、构建或测试。未独立验证截图与原始图标的字节级来源关系，未进行母语级翻译认证。本审查不授予完成批准。