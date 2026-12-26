# DSH Remote 极简部署教程（普通用户版）

> [!IMPORTANT]
> **本项目已冻结，不再维护。** 官方 `dsh web` 现已内置「设置 → 远程连接」（二维码 / 登录链接 / 设备配对），入口只在 `dsh web` 中提供，通常不需要再部署本项目。
> 现有脚本与文档保持可用。停止方法见第八步。

> 目标：让一台 Windows 电脑变成你自己的 DSH 远程服务器。
> 完整版见 [DEPLOY.md](../DEPLOY.md)。

## 你需要准备

- 一台 Windows 电脑
- Node.js 18+
- cloudflared

## 第一步：安装 DSH

```bash
npm i -g @deepseek-ai/dsh
```

## 第二步：安装 cloudflared

```bash
winget install cloudflare.cloudflared
```

## 第三步：获取本项目文件

下载 GitHub 仓库：

```
https://github.com/hongshuxifan321/dsh-mobile-app
```

把 `server/` 目录复制到电脑上，例如：

```
C:\dsh-server\
```

## 第四步：配置

1. 复制配置文件：
   ```
   C:\dsh-server\tools\dsh-config.example.txt
   ```
   改名为：
   ```
   C:\dsh-server\tools\dsh-config.txt
   ```
2. 编辑 `dsh-config.txt`，填写你自己的四项（缺任何一项 `start-dsh.ps1` 都会直接退出）：
   - `DOMAIN`（固定域名）
   - `SUBDOMAIN_ID`
   - `DNSHE_KEY`
   - `DNSHE_SECRET`

> 固定域名在 https://www.dnshe.com 免费注册，具体步骤见 [DEPLOY.md](../DEPLOY.md) 第三节。

## 第五步：安装插件到 DSH

1. 把 `C:\dsh-server\plugin` 复制到一个固定位置（建议纯英文路径），例如 `C:\dsh-plugin-dev`；
2. 执行：

   ```
   dsh plugin --profile web add file:C:\dsh-plugin-dev
   ```

登录凭证不用配置：插件首次启动会自动生成密码并写入 `~\.dsh\mobile-remote.auth`（用户名 `dsh`），用记事本打开查看。想自定义见 [DEPLOY.md](../DEPLOY.md) 第四节。

## 第六步：启动

双击或运行：

```
C:\dsh-server\tools\start-dsh.ps1
```

启动后查看当前手机访问地址：

```
C:\dsh-server\tools\last-phone-url.txt
```

## 第七步：手机连接

- Android：安装 APK，填写你的服务器地址
- iPhone / 鸿蒙 / 其他：打开 PWA，填写你的服务器地址
- 临时测试：浏览器直接打开隧道 URL

## 第八步：停止

```
C:\dsh-server\tools\stop-dsh.ps1
```

它关闭隧道和守护，保留 `dsh web`。想连 8082 代理一起关掉，再执行
`dsh plugin --profile web remove dsh-plugin-mobile-remote`。详见 [DEPLOY.md](../DEPLOY.md) 第九节。

## 常见问题

| 问题 | 处理 |
|---|---|
| 启动报 missing config | 检查 `dsh-config.txt` 四项是否都填写了 |
| 手机连不上 | 确认第五步的插件已安装；电脑开机、联网、start-dsh.ps1 在运行 |
| 域名打不开 | 等 DNS 生效，或重启 start-dsh.ps1 |
