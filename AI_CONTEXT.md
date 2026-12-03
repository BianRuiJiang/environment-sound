# 环境声音项目记忆

## 项目目标

- 提供 `index.html` 单文件环境声音检测页面，在浏览器本地估算环境噪声。
- 同时发布 GitHub Pages 和国内可直连的 VPS 入口。
- 不录制、不上传音频；麦克风权限只在用户交互后请求。

## 当前要求

- 始终使用中文沟通，结论先行，表达简洁。
- 代码注释使用中文。
- 国内访问不依赖代理或 VPN。
- 修改后检查桌面和手机视口，确认页面无横向溢出、文字不重叠。

## 关键设计

- `index.html` 是完整页面，包含样式和逻辑，不依赖第三方 CDN。
- GitHub Pages 地址：`https://bianruijiang.github.io/environment-sound/`。
- VPS 直连地址：`https://sound-c7557d16.cormevuli.shop/`。
- VPS 静态网关位于 `server/static-server.mjs`，监听 `127.0.0.1:8789`。
- 现有 Cloudflare Tunnel 将国内入口映射至静态网关；`8789` 与其他项目端口隔离。
- VPS 地址、隧道 ID 和域名保存在 `.env.vps.local`，该文件不进入 Git。
- 部署入口为 `scripts/deploy-vps.sh`，支持重复执行和原子切换静态文件。

## 进度

- 2026-12-03：创建 GitHub 仓库 `BianRuiJiang/environment-sound`。
- 2026-12-03：补充静态网关、VPS 部署脚本和项目记忆。
- 2026-12-03：待完成 GitHub Pages 启用、代码推送、VPS 上线和公网验证。

## 待办

- 推送 `main` 分支并启用 GitHub Pages。
- 部署 VPS 静态服务并创建 `sound-c7557d16.cormevuli.shop` DNS 记录。
- 验证 GitHub Pages、国内入口、手机与桌面显示及麦克风 HTTPS 安全上下文。

