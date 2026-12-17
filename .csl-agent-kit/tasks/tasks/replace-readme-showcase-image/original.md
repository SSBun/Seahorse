# 使用用户提供的清晰图片替换 README 展示图

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 14:37) |
| Artifacts | [Artifacts](../artifacts/replace-readme-showcase-image/) |
| Kind | Task |

## Scope

用户明确指定一张3990×2530 PNG作为README展示图，直接使用原始文件。仅替换共享图片、同步十语图注和素材来源说明；不重新拍摄或渲染，不改徽章/赞助配置，不提交、推送或发布。

## Plan

1. 原样复制指定PNG，核对完整字节与分辨率。
2. 同步十种语言图注和来源说明，检查共享路径与最终呈现。

## Execution Log

### 001 — 原图已替换，说明同步

用户反馈上一版不清晰并指定新图，属于确定文件的局部替换，无需另选设计。已复制原始PNG到docs/assets/library.png，未缩放、重压缩或重新合成；原图和目标完整字节一致，3990×2530，6018167字节，SHA256为5a9fbad4ec83ab60360fbb46c553e40e13fd78af424b360e140e957cad56f5cb。十语图注改为实际收藏库预览，不再声称示例库或v1.15.1；素材说明明确新图来源与版本未单独验证。上一版原始窗口和SVG保留供既有审查记录引用，但明确不用于当前PNG导出。

### 002 — 呈现与完整性验证

十份README的共享图片路径均解析到新library.png，图注不再包含旧版本或示例库声明。使用当前英文README的GitHub Markdown API渲染结果本地预览，浏览器实际解码3990×2530原图，9/9图片加载，页面无横向溢出；已目视检查 [预览](../artifacts/replace-readme-showcase-image/evidence/readme-preview.png)。git diff --check通过。没有构建、运行测试、提交或推送。

## Task Summary

**README 展示素材**：[素材目录](../../docs/assets/)使用用户原始PNG替换共享展示图，更新来源与旧版排版源的区别。

**多语言图注**：[英文](../../README.md)、[简体中文](../../README_ZH.md)及[翻译目录](../../docs/i18n/)仅更新图片图注，移除不适用于新图的示例库与版本说明。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 复用共享图片路径，仅原样复制指定文件和同步相关说明，无重新合成、依赖或产品改动。 | 上一版源文件保留供既有审查引用，维护说明已区分，不作为当前导出源。 |
| 稳定性 | S | 原图与目标完整字节、SHA256及3990×2530尺寸一致，十语路径与图注检查和实际GFM预览通过。 | 未运行构建或测试；本次没有运行时变更。 |
| 完整性 | S | 指定原图已用于十份README，来源说明同步，9/9图片加载且无横向溢出。 | 未提交或推送，符合当前授权范围；不额外推断截图中的应用版本。 |

## Target
- [x] T1: README使用用户指定图片的原始字节与分辨率，各语言图注及素材来源说明与新图一致。

## Result

- T1: 用户指定PNG已原样替换共享library.png，完整字节及SHA256一致，3990×2530、6018167字节；十语图注和素材说明同步，所有共享路径正确，GFM实际预览9/9图片加载且无横向溢出，git diff --check通过。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 用户明确指定的原图替换和对应说明更新，范围确定且无应用逻辑、资金账户或远程操作。
- Snapshot: snapshot:tasks/artifacts/replace-readme-showcase-image/evidence/d8cd17289ea0d5827e2ccd2041ddf3e46c8fdc353fb2b4e07a6ef174ab07c2b1.json#d8cd17289ea0d5827e2ccd2041ddf3e46c8fdc353fb2b4e07a6ef174ab07c2b1
- Evidence: Execution Log 001/002、Self Assessment及readme-preview.png记录实际检查。
- Result clarity: 使用用户给定的唯一PNG原始字节与分辨率，不另选图片或重做设计。
- Bounded impact: 共用资源路径保持不变，十种语言仅更新图注；旧版源文件保留用于既有审查引用，说明已准确区分。
- Low risk: 可逆本地素材与文案变更，不影响应用、徽章、赞助或远程设置；不伪称新截图版本。
- Sufficient verification: 完整字节比较、SHA256、sips尺寸、十语路径及旧版本图注检查、GFM浏览器实际加载与diff空白检查通过。
- Task fingerprint: 88529fc9c4f0f3e511347a4955c60ebb3c87bb7b23c9409bc4b4b8bf5d159a57

## Verification

- Passed: 最终重新核对用户原始PNG与目标文件完整字节及SHA256一致；当前13文件快照覆盖图片、十语图注、来源说明及页面预览，未构建测试或提交推送。
