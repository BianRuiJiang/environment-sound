#!/usr/bin/env bash
set -Eeuo pipefail

# 本地打包静态页面，上传 VPS 并接入现有 Cloudflare Tunnel。
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_TARBALL="${DIST_TARBALL:-/private/tmp/environment-sound-dist.tgz}"
VPS_ENV="${VPS_ENV:-$PROJECT_ROOT/.env.vps.local}"
VPS_KEY="${VPS_KEY:-$HOME/Desktop/ChatGPT/项目/自建vps/vps_ed25519}"
KNOWN_HOSTS="${KNOWN_HOSTS:-$HOME/Desktop/ChatGPT/项目/自建vps/known_hosts}"

if test -f "$VPS_ENV"; then
  set -a
  # shellcheck disable=SC1090
  source "$VPS_ENV"
  set +a
fi
: "${VPS:?请在 $VPS_ENV 配置 VPS}"
: "${TUNNEL_ID:?请在 $VPS_ENV 配置 TUNNEL_ID}"
: "${PUBLIC_HOST:?请在 $VPS_ENV 配置 PUBLIC_HOST}"

test -s "$PROJECT_ROOT/index.html"
test -s "$PROJECT_ROOT/server/static-server.mjs"
tar -czf "$DIST_TARBALL" -C "$PROJECT_ROOT" index.html .nojekyll

SSH_OPTIONS=(
  -i "$VPS_KEY"
  -o "UserKnownHostsFile=$KNOWN_HOSTS"
  -o BatchMode=yes
)

ssh "${SSH_OPTIONS[@]}" "$VPS" \
  "cloudflared tunnel route dns --overwrite-dns '$TUNNEL_ID' '$PUBLIC_HOST'"

scp "${SSH_OPTIONS[@]}" \
  "$DIST_TARBALL" "$PROJECT_ROOT/server/static-server.mjs" "$VPS:/tmp/"

ssh "${SSH_OPTIONS[@]}" "$VPS" "PUBLIC_HOST='$PUBLIC_HOST' bash -s" <<'REMOTE'
set -Eeuo pipefail

install -d -m 755 /opt/environment-sound
id environment-sound >/dev/null 2>&1 || \
  useradd --system --home /opt/environment-sound --shell /usr/sbin/nologin environment-sound

rm -rf /opt/environment-sound/dist.next
install -d -m 755 /opt/environment-sound/dist.next
tar -xzf /tmp/environment-sound-dist.tgz -C /opt/environment-sound/dist.next
test -s /opt/environment-sound/dist.next/index.html

backup="dist.bak-$(date -u +%Y%m%dT%H%M%SZ)"
if test -d /opt/environment-sound/dist; then
  mv /opt/environment-sound/dist "/opt/environment-sound/$backup"
fi
mv /opt/environment-sound/dist.next /opt/environment-sound/dist

install -m 755 /tmp/static-server.mjs /opt/environment-sound/static-server.mjs

cat > /etc/systemd/system/environment-sound.service <<'UNIT'
[Unit]
Description=Environment Sound static gateway
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=environment-sound
WorkingDirectory=/opt/environment-sound
Environment=PORT=8789
ExecStart=/usr/bin/node /opt/environment-sound/static-server.mjs /opt/environment-sound/dist
Restart=always
RestartSec=2
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
UNIT

python3 - <<'PY'
import os
from pathlib import Path

path = Path('/etc/cloudflared/config.yml')
text = path.read_text()
host = os.environ['PUBLIC_HOST']
block = f'  - hostname: {host}\n    service: http://127.0.0.1:8789\n'
marker = '  - service: http_status:404'

if host not in text:
    if marker not in text:
        raise SystemExit('找不到 cloudflared 兜底规则')
    path.write_text(text.replace(marker, block + marker, 1))
PY

systemctl daemon-reload
systemctl enable --now environment-sound
systemctl restart environment-sound
sleep 1
systemctl is-active environment-sound
curl -fsS http://127.0.0.1:8789/healthz
curl -fsS -o /dev/null -w '\nlocal_static=%{http_code}\n' http://127.0.0.1:8789/

cloudflared tunnel ingress validate
systemctl restart cloudflared
sleep 2
systemctl is-active cloudflared
rm -f /tmp/environment-sound-dist.tgz /tmp/static-server.mjs
REMOTE

ssh "${SSH_OPTIONS[@]}" "$VPS" 'systemctl is-active environment-sound cloudflared'
echo "部署完成：https://${PUBLIC_HOST}/"
