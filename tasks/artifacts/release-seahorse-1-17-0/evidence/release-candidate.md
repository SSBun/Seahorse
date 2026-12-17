# Seahorse 1.17.0 发布候选

## 版本与范围

- 发布提交 `01053e7446c92213665fad299d056eaeb71fe582`，标题 `release: prepare Seahorse 1.17.0`，正文 `[skip ci]`。
- 从 `1.16.0`（构建 17）升级到 `1.17.0`（构建 18），发布 Apple Silicon macOS 15.2+ 安装包。
- 发布提交仅修改 Xcode 版本、更新日志、多语言 README 和 Raycast 的应用下载链接。包含当前本地 main 的十个既有提交。Sparkle 条目准备在远端资产验证后单独提交。
- 公开仓库 `SSBun/Seahorse`，默认分支 `main`。预定 annotated tag 为 `v1.17.0`，公开发布标题为 `Seahorse v1.17.0`。之前的远端 main 位于 `d94213f4509f9d1dd2a104e6b0f0b20f4790be60`，最后一次核对时没有目标标签或 Release。

## 资产

本地目录为 `dist/Seahorse-1.17.0_20261212_222536/`。上传前复核这些摘要。

| 资产 | 大小（字节） | SHA-256 |
| --- | ---: | --- |
| `Seahorse-1.17.0.dmg` | 87360557 | `5247b57311fa18f08700e300fecac159c1f8e6e54d91f3f02b333d199ec49d33` |
| `Seahorse-1.17.0.dmg.sha256` | 86 | `19f088890511f2d7e098cf08d43e3e48c852e69d9e0457ed283fa2a3e0c7ae7e` |

同目录的 `release-notes.md` 摘要为 `7d7350ab24729d207db798c6bb8787ba2d7accce14608f412db28ca4463e2169`。预备 `appcast.xml` 摘要为 `8f21927d4eb53375c2d2ee87c7ba7e13bac126a7bffd03aa18f40d6e5553385f`。

## 已核对的结果与限制

- 现有脚本的 Release 构建、`hdiutil verify`、归档 SHA-256 验证与挂载应用 `codesign --verify --deep --strict` 均通过。应用和内置 Node helper 为 arm64，内置 Node 22.22.3、helper JavaScript、Sparkle 框架和 Markdown 资源均在包内。
- 使用 Apple Development 签名，Team ID `2795FFTPWT`，带 `get-task-allow=true`。未经公证，DMG 没有 stapled ticket。本机 Gatekeeper 评估已禁用，无法据此验证其他 Mac 的首次启动。
- 通过原有 Keychain 账户生成 Sparkle 签名。核对了版本、构建号、最低系统、架构、预计 HTTPS URL 和归档长度。Sparkle 验签和用应用内公钥独立验证 Ed25519 均通过。
- 包内生产 Node 依赖的 npm audit 报告 12 项，其中 2 critical、6 high、4 moderate。没有变更依赖版本。本轮未运行项目测试套件、真实安装或客户端升级。

## 待确认的远端动作

仅在用户接受具体资产及上述限制后执行。发布提交的 `[skip ci]` 用来跳过标签触发的打包流程，避免覆盖经本地签名的字节。推送标签后核对标签指向及是否存在竞争的工作流或 Release，再创建公开 Release。

```bash
git tag -a v1.17.0 01053e7446c92213665fad299d056eaeb71fe582 -m 'Seahorse v1.17.0'
git push origin refs/tags/v1.17.0
gh release create v1.17.0 \
  dist/Seahorse-1.17.0_20261212_222536/Seahorse-1.17.0.dmg \
  dist/Seahorse-1.17.0_20261212_222536/Seahorse-1.17.0.dmg.sha256 \
  --repo SSBun/Seahorse --verify-tag --title 'Seahorse v1.17.0' \
  --notes-file dist/Seahorse-1.17.0_20261212_222536/release-notes.md
```

独立下载两份资产，核对公开 HTTP 状态、长度和 SHA-256 后，复制已签名的更新源并推送默认分支。随后等待 GitHub Pages 生效，抓取公开 appcast 并对远端 DMG 验签。

```bash
cp dist/Seahorse-1.17.0_20261212_222536/appcast.xml docs/appcast.xml
git add -- docs/appcast.xml
git commit -m 'release: publish the Seahorse 1.17.0 Sparkle feed'
git push origin main
```
