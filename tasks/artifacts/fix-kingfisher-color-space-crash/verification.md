# Kingfisher 颜色空间崩溃修复验证

## 结论

将 Kingfisher 从 8.6.2 升级到检查时 GitHub 最新稳定版 8.17.1。仅修改工程最低版本约束及 Package.resolved 的 Kingfisher revision/version。其他依赖保持原版本，没有修改应用源代码。

## 根因与实际入口

用户日志最后显示 `CGColorSpace doesn't support output`，随后在 `GraphicsContext.swift:51` 触发 fatal error。同时间系统报告 `Seahorse-2026-12-07-190143.ips` 显示版本 1.15.1 (16)，SIGTRAP，故障线程 4，调用链为磁盘缓存读取 → `kf.decoded(scale:)` → `draw` → `GraphicsContext.current` → `assertionFailure`。当前 StandardCardView 两个本地／远程图片入口启用了 `.backgroundDecode()`。

8.17.1 的 BitmapContextDescriptor.makeContext 在原始颜色空间不能创建 CGContext 时改用 device RGB；另对 16 位灰度加透明度采用 RGB。此保护直接覆盖观察到的上下文创建失败路径。该版本仍保留所有上下文均失败时的断言，不能概括为消除了所有潜在图片崩溃。

## 验证

- GitHub `/releases/latest` 返回稳定版 8.17.1，标签指向 commit `46e639b1ad2e1ae04ed546aded9193994bc33eae`。
- `xcodebuild -list -project Seahorse.xcodeproj -onlyUsePackageVersionsFromResolvedFile` 确认解析并 checkout Kingfisher 8.17.1；scheme 为 Seahorse。
- Debug 构建：`xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' -onlyUsePackageVersionsFromResolvedFile build CODE_SIGNING_ALLOWED=NO`。退出成功，日志含 `BUILD SUCCEEDED`。仍有构建警告，未宣称零警告。
- 对比同一张合成 Lab 图片：直接从锁定的 8.6.2 Git blob 编译原 GraphicsContext，退出 -5 并在第51行报相同错误；8.17.1 源文件退出0，输出16×16 RGB。见 `evidence/context-comparison.log` 和 `evidence/main.swift`。
- 独立诊断链接本次应用 Debug 产物的 `Kingfisher.o` 和 swiftmodule，对 Lab、8位RGB透明图片、8位灰度、16位灰度加透明度分别执行公开 `kf.decoded(scale:)`，再将 TIFF 原始数据存入临时 ImageCache，执行启用 `.backgroundDecode` 的磁盘读取。四组均成功，尺寸保持16×16，统一RGBA绘制后与原图逐字节最大差均为0。Lab TIFF 读回仍是 Lab，确认缓存路径覆盖问题颜色空间。见 `evidence/ImageDecodeDiagnostic.swift` 和 `evidence/decode.log`。临时目录结束时删除，没有访问用户实际缓存或资料库。
- 诊断编译使用 `swiftc -parse-as-library -profile-generate -I <Debug产品目录> evidence/ImageDecodeDiagnostic.swift <Debug产品目录>/Kingfisher.o -o /tmp/seahorse-image-decode-diagnostic -framework AppKit`。产物目录见 build.log。首次链接缺少 coverage runtime，补充与产物匹配的 `-profile-generate` 后编译运行成功。
- 工程 plutil 语法检查通过；最终差异检查及其他依赖不变检查见 `evidence/final-checks.log`。

## 限制

原始触发图片未从日志识别；本次用相同颜色空间故障的合成图片复现和验证，未声称找到了该原始文件。没有启动或操作最终应用界面，也没有完整资料库的端到端浏览验证。未运行单元测试或项目测试套件。未提交、推送或发布。签名关闭的 Debug 构建不验证分发签名、公证或安装更新。
