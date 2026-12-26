# 更新日志

## [2026-12-26] 项目冻结

- **项目停止维护，仅存档。** 本项目是给 `dsh web` 加「手机远程访问」的方案；官方 `dsh web` 现已内置「远程连接」（v0.2.3-alpha.1 加入远程登录，v0.3.0-rc.1 加入远程连接设置），本项目不再有继续维护的必要。2026-10-21 之后没有功能性改动，现有功能保持可用，但不再修 bug、不适配新版本 DSH
- 文档：README / DEPLOY / QUICKSTART / BOUNDARIES 标注冻结；`DEPLOY.md` 新增「九、停止与卸载」
- 脚本：新增 `server/tools/stop-dsh.ps1`（停止）与 `server/tools/install-watchdog.ps1`（注册守护计划任务），运行与停止两头配齐
- 修正：部署文档里插件应装入 `web` 档案（`dsh web` 等同于 `--profile web`），此前误写为 `desktop`
- 修正：极简部署教程补上「安装插件到 DSH」一步；`dsh-config.txt` 四项均为必填
- 修正：登录凭证只存在 `~/.dsh/mobile-remote.auth`，文档里残留的「在 `cordis.patch.yml` 里设置」已过时

## [2026-08-16]

### 新增
- PWA 通用客户端
  - 支持 iPhone / 鸿蒙 / 其他平台
  - 支持裸域名自动发现隧道
  - 支持深色 / 浅色切换
  - 密码仅保存在页面内存中
- 使用边界与拓展说明 `docs/BOUNDARIES.md`
- PWA 添加到主屏幕教程 `docs/PWA-INSTALL.md`
- 极简部署教程 `docs/QUICKSTART.md`

### 改进
- Android 图标改为黑白风格（黑底 + 白气泡 + DSH 黑鲸鱼）
- Android 顶部栏 / 状态栏黑白化
- 设置弹窗隐私脱敏，不再预填私人信息
- 公开仓库示例域名脱敏
- CI 每次构建成功自动发布 GitHub Release
- Release APK 使用带版本号文件名，避免下载缓存旧图标

### 移除
- 原生 iOS / 鸿蒙工程（改为 PWA 跨平台方案）
- 旧的 HANDOFF / AGENT-START 文档（内容合并入 MAINTENANCE.md）

### 修复
- PWA 填裸域名 404 问题（自动发现隧道）
- PWA Service Worker 旧缓存问题（导航优先网络）
- PWA 泄露真实固定域名问题
- 鸿蒙 ohpm 依赖不可用问题（已移除相关工程）
