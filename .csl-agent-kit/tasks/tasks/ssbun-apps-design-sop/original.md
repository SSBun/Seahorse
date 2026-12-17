# 归档 SSBun Apps 跨项目设计规范与素材

| Field | Value |
| --- | --- |
| Status | Blocked (2026-12-11 16:07) |
| Kind | Task |
| Parent | ssbun-apps-brand-integration |

## Target
- [x] T1: 用户级 SOP 具备可定位的品牌原稿、favicon、家族图标、配色和官网及原生界面的设计规则，引用均有效。
- [ ] T2: 按配置同步新 SOP 和本次新增素材，状态核对无剩余差异。

## Execution Log

### 001 — 归档设计规范和媒体

新增用户级 `design/ssbun-apps-design.md`。参考目录存有浅深 SVG 标志、两种 Favicon 格式和已核对的 Seahorse 首页及页脚 WebP。规范用相对链接复用原海洋家族图像和清单。发现器识别新 SOP，15 个相对链接均有效。Chromium 解码并渲染浅深标志，ImageMagick 核对 ICO 尺寸及截图。

### 002 — 核对 iCloud 镜像的同步阻塞

本机使用 Restore CLI 2.0.0 的本地构建。备份预检命中现有 CSL Agent Kit 数据目录的运行时套接字，报 `UNSUPPORTED_SOURCE_TYPE`。状态检查报 `MIRROR_LAYOUT_MISMATCH`，镜像根目录存在额外的 `.restore-manifest 2.json`。核对设定的镜像目录，新 SOP 与参考目录均未写入。保持配置、运行时文件及镜像原样。

## Task Summary

**用户级设计规范** [SSBun Apps 规范](file:///Users/caishilin/.csl-agent-kit/sops/design/ssbun-apps-design.md)记录目录、应用官网与原生界面的家族规则。[本地参考目录](file:///Users/caishilin/.csl-agent-kit/sops/design/references/ssbun-apps-design/)保存标志、标签图标及网页示例。

## Block

- Reason: Restore CLI 备份预检拒绝现有数据目录中的运行时套接字，状态检查发现 iCloud 镜像含额外清单副本，新 SOP 及六份素材未同步。
- Unblock when: 现有 Restore 配置的备份预检能够安全列出本次七个文件，镜像状态检查可以通过。

## Result

- T1: 新 SOP 可发现，15 个引用可解析，两份标志经 Chromium 解码，归档 Favicon 与获选版本字节相同，两个网页截图可解码。
