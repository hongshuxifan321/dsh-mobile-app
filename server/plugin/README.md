# dsh-plugin-mobile-remote

> **本项目已冻结，不再维护。** 它是给 `dsh web` 加「手机远程访问」的插件；官方 `dsh web` 现已内置「远程连接」（设置 → 远程连接），本项目因此停止维护。2026-10-21 之后不再修 bug、不加功能、不适配新版本 DSH，仅作存档。

让手机（安卓 / 苹果 / 鸿蒙）随时随地安全地指挥电脑上的 DeepSeek Harness（DSH）。一条命令安装，扫码即用。

## 快速开始

```bash
# 1. 安装插件（本项目针对 dsh web，即 --profile web；桌面应用的 desktop 档案未适配）
dsh plugin --profile web add file:<插件目录>

# 2. 启动 DSH（默认端口 3080 = 插件 upstreamPort）
dsh web
```

启动后插件自动完成下面这些事（日志可见）。随附的 `cordis.patch.yml` 已把 `tunnelEnabled` 设为 `false`，隧道交给 `start-dsh.ps1` 负责，所以平时只会看到第一行；改成 `true` 则插件自己起隧道：

```
[mobile-remote] 认证代理已启动：0.0.0.0:8082 → 127.0.0.1:3080（用户：dsh，密码见配置，勿外泄）
[mobile-remote] 隧道已就绪（手机端）：https://xxxx.trycloudflare.com/mobile
[mobile-remote] 登录用户：dsh（密码在插件配置中，勿外泄）
[mobile-remote] 手机扫码直达：
[二维码]
```

手机浏览器打开隧道 URL → 输密码 → 完整操作 DSH（工作区、会话、文件浏览全可用）。

完整的运行与停止步骤（固定域名、开机自启、守护、停止、卸载）见仓库的 `DEPLOY.md`。

## 停止与卸载

- 停止隧道、守护、开机自启（保留 `dsh web`）：运行 `stop-dsh.ps1`
- 彻底停用，连 8082 认证代理一起关掉：`dsh plugin --profile web remove dsh-plugin-mobile-remote`，然后重启 `dsh web`

## 移动端访问方式

当前移动端方案为：**官方 Web UI 本体 + 代理注入移动适配 CSS**（功能与网页端完全一致）。

- `/mobile` 路径已 302 重定向到 `/`，旧的独立移动 UI 已废弃
- 手机浏览器直接打开隧道 URL，输入密码后即可使用官方 UI
- 另有 **PWA 通用客户端**（GitHub Pages 托管），适用于 iPhone / 鸿蒙等平台：
  - 地址：<https://hongshuxifan321.github.io/dsh-mobile-app/pwa/>
  - 用户填写自己的服务器地址 / 用户名 / 密码即可连接
- Android 另有原生 WebView APK，源码在公开仓库 `dsh-mobile-app` 的 `app/`

## 原理

```
手机浏览器 (PWA) → HTTPS 隧道 (cloudflared) → 认证代理 (插件内嵌, 密码校验) → DSH web (127.0.0.1:3080)
```

为什么需要这三层（都是官方约束逼出来的）：

| 官方约束 | 我们的对策 |
|---|---|
| DSH 禁止绑定 0.0.0.0（官方安全设计，防止 RCE 暴露到网络） | 认证代理监听对外端口，DSH 保持 127.0.0.1 |
| `trustedHosts` 明确**不是认证层**——任何拿到 URL 的人都能执行 shell | 认证代理是唯一认证边界：Basic Auth 密码校验（`timingSafeEqual` 防时序攻击） |
| 原生目录选择器（`pickDirectory`）锁 loopback，远程一律 403 | 插件自动注入 **browse** 目录选择器（`listDirectory` API，远程可用）——无需手动改配置 |
| 浏览器信任围栏校验 Host/Origin 一致性；settings/credentials 等特权方法只对 loopback 开放 | 认证代理把 Host/Origin 成对改写为 `127.0.0.1:<upstreamPort>`（loopback 伪装），DSH 端无需跟随隧道域名。⚠️不要改回 `dsh.remote` 方案（设置保存 403、内测声明弹窗关不掉，已两次踩坑） |

## 安全说明（重要）

- **密码即边界**：认证代理是唯一入口，未认证一律 401。密码自动生成，存于 `~/.dsh/mobile-remote.auth`（0600 权限），可自行修改
- **隧道是临时域名**：trycloudflare 临时隧道每次重启变化。本项目的做法是 `start-dsh.ps1`：隧道域名一变，就通过 DNSHE API 把固定域名 CNAME 指过去。也可以改用 Cloudflare named tunnel + 自有域名，或 Tailscale
- **原生目录选择器（`pickDirectory`）远程仍 403**（官方锁 loopback），插件已自动换成 browse 选择器；settings/credentials 等经 loopback 改写后远程可用
- **明文 HTTP 不可行**：官方 UI 依赖 Web Crypto API（secure context），必须 HTTPS——这正是隧道的作用

## 配置项

插件配置通过 DSH 配置层（`cordis.patch.yml` 或 `--patch` 覆盖）：

```yaml
- id: mobile-remote
  name: '<包名>'
  config:
    proxyPort: 8082        # 认证代理对外端口
    upstreamPort: 3080     # DSH web 实际端口（DSH 默认 3080；DSH 换端口时同步改这里）
    tunnelEnabled: true    # 是否启动隧道
    passwordFile: ~        # 密码文件路径（缺省 ~/.dsh/mobile-remote.auth）
    cloudflaredPath: ~     # cloudflared 路径（缺省自动探测 PATH + winget 安装位）
```

## 依赖

- Node.js + DSH（`npx @deepseek-ai/dsh web`）
- cloudflared（隧道）：`winget install cloudflare.cloudflared` 或自行安装

## 踩坑记录（给维护者）

这些坑都来自真实排查，是文档级资产：

1. **`--host 0.0.0.0` 被官方硬拒绝**：DSH 启动器直接报错。远程访问只能走「代理 + 127.0.0.1」
2. **转发时改 Host 头 = 全部 /api 403**：认证代理最初把 Host 覆盖为 127.0.0.1，fence 的 Origin 检查（`new URL(origin).host === hostUrl.host`）失败。转发必须保留/统一改写 Host 与 Origin 成对出现
3. **auto 目录选择器的盲区**：`directory-picker-auto` 只看服务绑定判定（Windows + 127.0.0.1 → native），想不到浏览器在远程。远程场景必须固定 browse
4. **插件 patch 注入**：包通过 `package.json` 的 `dsh.bundle.patch` 声明自己的 patch 层，自动应用在 bundle 之后——用户零手动配置（微信插件需手动编辑 patch，本插件已消除）
5. **Cordis 插件配置校验**：Config 必须声明 zod 依赖（版本与 Cordis 兼容，^4.3.6），挂载行需带显式 config（否则 `expected object, received undefined`）
6. **pnpm file: 链接缓存**：本地开发改插件代码后必须 `rm` + `add` 重装，否则读旧代码
7. **cloudflared URL 在 stderr**：trycloudflare URL 输出在 stderr 流，不是 stdout
8. **`.env` 文件名冲突**：DSH 启动时会加载项目目录的 `.env` 并拒绝「启动环境级」变量——密码文件不要叫 `.env`
