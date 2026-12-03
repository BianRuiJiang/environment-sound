# 环境声音

一个在浏览器本地实时估算环境噪声的单文件 Web 应用。页面不会录音或上传声音，麦克风数据只在当前设备中计算。

## 在线地址

- GitHub Pages：<https://bianruijiang.github.io/environment-sound/>
- 国内直连入口：<https://sound-c7557d16.cormevuli.shop/>

## 本地预览

麦克风 API 需要安全上下文。直接打开本地文件通常无法授权麦克风，建议启动本地 HTTP 服务：

```bash
python3 -m http.server 8080
```

然后访问 `http://localhost:8080/`。

## 部署

GitHub 部分直接推送 `main` 分支，并在仓库 Pages 设置中选择 `Deploy from a branch`，分支为 `main`、目录为 `/ (root)`。

VPS 部分使用现有 RackNerd 服务器和 Cloudflare Tunnel。域名、VPS、隧道信息只保存在未提交的 `.env.vps.local` 中：

```bash
./scripts/deploy-vps.sh
```

脚本会部署静态网关到 `/opt/environment-sound`，监听 `127.0.0.1:8789`，并把 `sound-c7557d16.cormevuli.shop` 映射到该端口。

