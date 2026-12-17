# 部署 Seahorse 深海官网并绑定自定义域名

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-11 18:42) |
| Kind | Task |

## Target
- [x] T1: 通过现有 GitHub Actions 发布获选的 Seahorse 深海首页，线上可见无箭头的首屏 SSBun Apps 入口。
- [x] T2: 通过 Cloudflare CNAME 将 seahorse.ssbun.com 绑定到该 GitHub Pages 站点，验证自定义域名的 HTTPS 和新版页面。

## Execution Log

### 001 — 准备并推送发布版本

从获选深海预览生成正式 `docs/index.html`。移除内部评审说明，保留旧首页锚点、下载链接和原有更新源。Chromium 检查 1440、390、320 px，确认首页标志无箭头、链接都能解析、内嵌图片解码且无横向溢出。本机 Ruby 3.4 的 Jekyll 预构建受依赖加载限制，正式构建由仓库既有的 Ubuntu Ruby 3.3 Actions 验证。提交 `d94213f` 仅更改首页，已推送 `main`。

### 002 — 确认域名接入前提

公共 DNS 查询没有 `seahorse.ssbun.com` 的 A、AAAA 或 CNAME 记录。Cloudflare 浏览器空间 67 停在登录页。GitHub Pages 当前无自定义域名。现有应用更新源使用默认域名，应在绑定后验证其 HTTPS 跳转和内容。

### 003 — 验证 GitHub Pages 发布

Actions 运行 `48761878979` 的构建和部署均成功。通过公开 HTTPS 获取首页与 `appcast.xml`，均返回 200，文件内容分别与提交的新版首页和原有更新源完全一致。

### 004 — 配置自定义域名

用户完成 Cloudflare 登录。确认 `ssbun.com` 的记录列表中没有 `seahorse.ssbun.com`，在 GitHub Pages 保存该自定义域名，并在 Cloudflare 添加 `seahorse` 指向 `ssbun.github.io` 的仅 DNS CNAME。Google 和 Cloudflare 的公开 DNS 都返回新记录，域名已通过 HTTP 返回 200。等待 GitHub Pages 签发 HTTPS 证书。

### 005 — 核对 HTTPS 签发状态

在公共解析器已返回正确 CNAME 后，按 GitHub 的证书排查流程重新绑定一次相同域名。随后的 GitHub DNS 检查仍报告解析失败，证书状态为空。自定义域名通过 HTTP 返回新版首页和原始 `appcast.xml`，内容与发布版本一致。应用现有 GitHub Pages 更新源返回 301，暂时跳转到自定义域名的 HTTP 更新源。等待 GitHub 完成 HTTPS 签发，之后启用强制 HTTPS 并重验更新链路。

### 006 — 签发证书并强制 HTTPS

GitHub DNS 检查已通过。重新保存同一域名后，证书状态从 `new` 变为 `approved`。四个 GitHub Pages IPv4 边缘地址均成功验证 `seahorse.ssbun.com` 的 TLS 证书。开启强制 HTTPS，确认自定义域名的 HTTP 跳转、新首页和 `appcast.xml` 通过 HTTPS 返回。远端文件与发布内容一致。

### 007 — 验证旧版更新地址

重新发布同一提交，构建与部署运行 `48765797709` 成功。旧 GitHub Pages 更新 URL 最终通过 HTTPS 返回相同 `appcast.xml`。观察到 CDN 缓存命中仍可能先给出旧的 HTTP 跳转，再被强制跳回 HTTPS。未命中缓存的请求直接跳转到 HTTPS。未在已安装的 Mac 应用中触发更新。

## Task Summary

**Seahorse 官网** [首页源码](../../docs/index.html)使用已确认的深海布局。提交 `d94213f` 已由 GitHub Pages 发布。[自定义域名](https://seahorse.ssbun.com/)通过 Cloudflare 仅 DNS CNAME 接入，GitHub Pages 负责签发证书并强制 HTTPS。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 一份静态页面和一条 CNAME，沿用现有发布流程。 | GitHub Pages 管理证书。 |
| 稳定性 | A | 实测证书、HTTP 跳转、首页和更新源字节一致，Actions 运行成功。 | 旧入口的部分 CDN 缓存仍保留一跳 HTTP。 |
| 完整性 | S | 新版首页通过已绑定的域名对外使用 HTTPS。 | 未在 Mac 应用内执行更新。 |

## Result

- T1: 新版首页以提交 d94213f 发布，两次 Actions 部署成功，线上内容与提交一致。
- T2: 已保存 Cloudflare DNS only CNAME，GitHub Pages 证书为 approved，强制 HTTPS 已开启。核对域名证书、HTTP 重定向、新版首页和 appcast.xml 的内容。旧 CDN 缓存可能先跳一次 HTTP，再回 HTTPS。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 沿用现有 GitHub Pages 任务发布一份静态首页，并在授权子域名添加一条域名记录。
- Snapshot: d94213f4509f9d1dd2a104e6b0f0b20f4790be60 GitHub Actions 48761878979、48765797709，Cloudflare seahorse CNAME，GitHub Pages HTTPS approved
- Evidence: 执行日志 006–007，GitHub API、DNS 检查、四个 IPv4 边缘 TLS 和公开首页及更新源请求。
- Result clarity: 用户确认的新版首页和自定义域名均可外部访问。
- Bounded impact: 站点及其原更新源，TLS 由 GitHub Pages 管理。
- Low risk: 只修改指定站点和新增子域名记录，部署和状态更改可回退。
- Sufficient verification: HTTPS 强制已生效，实际响应内容匹配。说明旧地址的缓存和未触发 App 内更新。
- Task fingerprint: 76289fc3fc81771268326be38f41cda42b164b15dc16a8b0d424d3f6d80ce631

## Verification

- Passed: HTTPS 新首页和旧更新地址最终响应均为 200，内容与仓库一致，git diff --check 通过。未运行应用测试。
