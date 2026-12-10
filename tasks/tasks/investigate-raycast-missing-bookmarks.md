# 调查 Raycast 本地书签缺失

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-09 11:01) |
| Kind | Task |

## Target
- [x] T1: 查明 Raycast 未展示全部本地书签的原因，并说明证据及影响范围。

## Plan

1. 对比插件默认路径、主应用自定义路径和两份资料库的书签数量。

## Execution Log

### 001 — 路径不一致

插件源码及已安装构建均在 libraryFolder 未设置时读取 Application Support/Seahorse。主应用普通和沙盒偏好均记录 iCloud Drive/Seahorse 自定义路径，并保存安全作用域书签。默认库有 9 个有效书签；iCloud 库有 432 个书签，其中 426 个未删除，全部满足插件解析条件。没有结果数量上限。尚未读取 Raycast 实际偏好或观察 GUI；截图在工具中显示为黑色，不能确定可见条目数量。

## Task Summary

未修改交付文件，仅调查插件与本地资料库。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 只读比较实际 JSON 数量、偏好路径及已安装入口。 | 无已知实质缺口。 |
| Stability | A | 两个库均已解析统计，安装构建与源码默认路径一致。 | 未读取 Raycast 当前偏好，因此实际运行选择仍待用户核对。 |
| Completeness | A | 证实默认库和自定义库差异足以解释缺失，给出正确目录及数量。 | 截图黑色，不能确认界面数量；结论明确保留此边界。 |

## Result

- T1: 默认库只有9个书签，偏好指定的iCloud库有426个有效书签，均符合插件解析条件；源码及安装构建未设置libraryFolder时只读默认库。未确认Raycast当前偏好，故运行路径原因有此限制。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 只读调查，无交付文件变更
- Snapshot: 本地默认库23项/9书签；iCloud库436项/432书签/426未删除；当前源码及安装入口已对照
- Evidence: Python只读统计两份JSON；检查普通和沙盒应用偏好及已安装插件读取入口
- Task fingerprint: 4d0aedf608fb8fc6251e2b053faa52759d79efb40fc56f7f30b9ec751e00717a

## Verification

- Passed: 对比确认无数量截断，iCloud有效书签426个均符合解析条件，默认库9个；未修改任何库或配置，未运行测试，未观察GUI。
