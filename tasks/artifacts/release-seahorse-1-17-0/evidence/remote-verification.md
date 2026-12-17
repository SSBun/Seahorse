# Seahorse 1.17.0 远端发布验证

- GitHub API 返回稳定公开 Release `v1.17.0`，且标记为最新版。Release 既非草稿，也非预发布。annotated tag 对象为 `6b6a163e95b062a52daae86ab29da2747a76baab`，解引用指向 `01053e7446c92213665fad299d056eaeb71fe582`。 [GitHub Release](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0)
- 两个公开 HTTPS 下载最终均返回 HTTP 200。在隔离目录独立下载并分别逐字节比较候选文件，`.sha256` 校验通过。DMG 为 87,360,557 字节，SHA-256 为 `5247b57311fa18f08700e300fecac159c1f8e6e54d91f3f02b333d199ec49d33`。校验文件为 86 字节，SHA-256 为 `19f088890511f2d7e098cf08d43e3e48c852e69d9e0457ed283fa2a3e0c7ae7e`。
- 上传与独立下载校验完成后，推送 `64ad9a6f41b7c641b20f2b6fc72eb779b5007306` 至 main。它包含标签指向的发布提交。GitHub Pages 部署成功。 [部署运行](https://github.com/SSBun/Seahorse/actions/runs/48986813488)
- 无缓存请求读到两个域名的 appcast 字节一致，且与候选和仓库一致，SHA-256 为 `8f21927d4eb53375c2d2ee87c7ba7e13bac126a7bffd03aa18f40d6e5553385f`。首项为 1.17.0，构建 18，最低 macOS 15.2，arm64。URL 和 87,360,557 字节长度均对应远端资产。Sparkle 工具和 Node Ed25519 使用应用内现有公钥验证下载的 DMG 通过。 [应用更新源](https://ssbun.github.io/Seahorse/appcast.xml) · [自定义域名更新源](https://seahorse.ssbun.com/appcast.xml)
- GitHub 标签没有触发重复打包发布。未安装应用，未验证 Sparkle 客户端实际升级，未运行本轮项目测试套件。Apple Development 签名、未公证及生产 Node 依赖审计限制详见[候选验证](release-candidate.md)。
