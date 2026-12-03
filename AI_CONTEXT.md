# 环境声音项目记忆

## 项目目标

- 本地项目根目录：`/Users/bianruijiang/Desktop/ChatGPT/项目/环境声音检测小工具/`。
- 提供 `index.html` 单文件环境声音检测页面，在浏览器本地估算环境噪声。
- 同时发布 GitHub Pages 和国内可直连的 VPS 入口。
- 不录制、不上传音频；麦克风权限只在用户交互后请求。

## 当前要求

- 始终使用中文沟通，结论先行，表达简洁。
- 代码注释使用中文。
- 国内访问不依赖代理或 VPN。
- 修改后检查桌面和手机视口，确认页面无横向溢出、文字不重叠。
- 每次新增项目都必须发布到 GitHub，并登记到 `https://bianruijiang.github.io/projects/`。

## 关键设计

- `index.html` 是完整页面，包含样式和逻辑，不依赖第三方 CDN。
- GitHub Pages 地址：`https://bianruijiang.github.io/environment-sound/`。
- VPS 直连地址：`https://sound-c7557d16.cormevuli.shop/`。
- VPS 静态网关位于 `server/static-server.mjs`，监听 `127.0.0.1:8789`。
- 现有 Cloudflare Tunnel 将国内入口映射至静态网关；`8789` 与其他项目端口隔离。
- VPS 地址、隧道 ID 和域名保存在 `.env.vps.local`，该文件不进入 Git。
- 部署入口为 `scripts/deploy-vps.sh`，支持重复执行和原子切换静态文件。
- 项目导航使用独立仓库 `BianRuiJiang/BianRuiJiang.github.io`，项目卡片位于 `projects/index.html`。

## 进度

- 2026-12-03：创建 GitHub 仓库 `BianRuiJiang/environment-sound`。
- 2026-12-03：补充静态网关、VPS 部署脚本和项目记忆。
- 2026-12-03：已推送 `main` 并启用 GitHub Pages，发布源为 `main` 根目录。
- 2026-12-03：已部署 VPS 静态服务并创建 `sound-c7557d16.cormevuli.shop` 映射。
- 2026-12-03：已将“环境声音”加入项目导航页，项目总数更新为 8。
- 2026-12-03：完整 Git 仓库已迁移到用户的正式项目目录。

## 验证

- GitHub Pages 和 VPS 入口均返回 HTTP 200，三份 HTML 的 SHA-256 完全一致。
- VPS 的 `environment-sound` 与 `cloudflared` 服务均为 `active`，健康检查返回 `ok`。
- Chrome 设备模拟 `390×844`：页面宽度为 390px，无横向溢出，主题按钮完整可见。
- Chrome 设备模拟 `1440×900`：页面居中，无横向溢出。
- VPS HTTPS 页面的 `isSecureContext=true`，具备 `getUserMedia`；模拟点击后品牌进入监听状态，数值从 0 更新到 2 dB。
- 项目导航卡片已使用真实页面预览图，并链接 GitHub Pages 与源码仓库。

## 待办

- 暂无。

