# Raycast 跟随 Seahorse 当前资料库

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-09 15:52) |
| Kind | Task |

## Target
- [x] T1: Raycast 自动读取当前 Seahorse 资料库，包括自定义和 iCloud 目录，无需另选目录，当前426个有效书签可搜索，并保留海报及现有操作，不修改书签数据。

## Scope

仅调整 Raycast 插件资料库定位与相关配置、错误提示及文档；保留先前海报改动，不修改或迁移资料库数据。当前工程未启用 App Sandbox，读取 com.csl.cool.Seahorse 应用偏好。

## Plan

1. 读取 Seahorse 持久化存储目录配置，移除插件独立目录设置。
2. 核对实际读取结果与当前资料库，执行类型检查和构建。

## Decisions

用户在完整目标展示后回复 yes，接受自动跟随当前资料库、426个有效书签可搜索及既有行为保留。通过系统 Foundation 读取 StoragePathManager 在更改目录时保存的 seahorse.storage.customPath。未配置时保留应用默认目录；配置或数据读取失败不切换到其他库。更改应用目录后遵循应用重启提示。

## Execution Log

### 001 — 确认应用目录配置来源

StoragePathManager 更改位置时同时保存安全作用域书签和完整 customPath，并提示重启；StorageManager 在启动时固定资料库。当前工程未启用沙盒，当前用户偏好指向 iCloud Drive/Seahorse。未修改应用端或资料库。

### 002 — 完成自动目录读取及验证

插件加载或刷新时经 execFile 调用 osascript 的 Foundation 读取应用偏好，10秒超时；使用参数数组，不使用 shell 拼接。移除 libraryFolder 配置与无效的设置入口，更新错误提示及文档。类型检查、Raycast 构建及 git diff --check 成功。将实际 bookmarks.ts 经现有 esbuild 内存编译后调用 readBookmarks，得到426项，与当前资料库全部有效书签ID一致，空搜索返回426项，其中320项有海报。已安装构建包含新逻辑。未运行单元测试或测试套件，未在 Raycast GUI 观察实际显示；未来启用应用沙盒或仅安全书签发生路径移动时需另行核对偏好域及路径同步。

## Task Summary

**Raycast 插件**：[raycast-extension](../../raycast-extension/) 在加载及刷新时读取 Seahorse 的存储目录偏好，取消独立资料库选项，更新读取失败提示及使用文档。保留先前海报展示和搜索、打开、复制、刷新操作。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 复用系统 Foundation 和应用已有目录配置，不添加依赖或应用端改动，移除重复设置。 | 无已知当前范围内实质缺口。 |
| Stability | A | 类型检查及构建通过；实际函数读取426项且ID全部一致；读取失败由现有错误UI处理，不回退错误库。 | 未观察宿主GUI；依赖当前非沙盒应用的偏好域及应用保存的目录路径。 |
| Completeness | A | 实际当前库全部426项进入读取和空搜索，海报及动作保留，安装构建已更新。 | 无宿主视觉验证；应用变更目录后仍需按应用提示重启再刷新。 |

## Result

- T1: 实际readBookmarks读取应用配置指向的iCloud库426项，与全部有效书签ID一致；searchBookmarks空查询426项，320项携带海报。独立目录设置已移除，既有动作保留，未写入资料库。类型检查和Raycast构建成功，已安装构建确认新入口；GUI未观察。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 单一资料库定位修正，复用已有应用偏好，仅只读且可逆
- Snapshot: src/bookmarks.ts sha256 a8f1df09f25fd8314bd57d6b06f6cd9bd4eb9c2ddc82bb2f3c7d4de12d1b3ead; src/search-bookmarks.tsx sha256 d9b336afb76b64ec9d1b370f87db1b894f0e33acf78d5cd01165af44e03ba0e5; package.json sha256 28ebaf0651e556e923a75d971193587a932af1b7d9d55ea90395ed84aa24165e; README.md sha256 ed96c04bd91813b66c408461de20b04861d8f2238624b6ae091925afc42d29a6
- Evidence: 实际函数读取与当前库426个有效书签逐ID对照成功；类型检查、构建、差异检查成功
- Result clarity: 用户确认自动跟随当前应用目录，无需独立配置，保留既有操作
- Bounded impact: 限定插件读取路径与配置，当前非沙盒偏好域已核对，未更改应用数据
- Low risk: 固定系统命令和固定脚本，无shell插值，无写操作，失败显示错误
- Sufficient verification: 当前真实资料库的实际函数读取与搜索全部426项成功；安装构建更新，GUI视觉尚未观察
- Task fingerprint: 510596163c2af5166b310a75f37ae2002da9fc2ec301aab76ed4f9bb6aa9d23b

## Verification

- Passed: 最终四文件SHA256与记录一致，git diff --check通过；当前库426项读取和ID对照成功，未运行单元测试或测试套件，未进行GUI验证。
