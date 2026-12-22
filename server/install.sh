#!/usr/bin/env bash
# One-time setup on a fresh Ubuntu 24.04 server. Run as root:
#   bash install.sh bot.yourdomain.com
set -euo pipefail
DOMAIN="${1:?Usage: bash install.sh your.bot.domain}"

echo "==> Installing Docker"
apt-get update -y
apt-get install -y ca-certificates curl ufw unattended-upgrades
curl -fsSL https://get.docker.com | sh

echo "==> Firewall: allow SSH, HTTP, HTTPS only"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "==> Automatic security updates for Ubuntu"
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> Preparing /opt/n8n"
mkdir -p /opt/n8n/backups
cp docker-compose.yml Caddyfile backup.sh /opt/n8n/
chmod +x /opt/n8n/backup.sh
if [ ! -f /opt/n8n/.env ]; then
  KEY=$(openssl rand -hex 32)
  printf 'DOMAIN=%s\nN8N_ENCRYPTION_KEY=%s\n' "$DOMAIN" "$KEY" > /opt/n8n/.env
  chmod 600 /opt/n8n/.env
fi

echo "==> Starting n8n"
cd /opt/n8n
docker compose up -d

echo "==> Daily backup at 04:00"
( crontab -l 2>/dev/null | grep -v backup.sh; echo "0 4 * * * /opt/n8n/backup.sh >> /opt/n8n/backups/backup.log 2>&1" ) | crontab -

echo
echo "Done. Open https://$DOMAIN in a minute to create the n8n owner account."
echo "IMPORTANT: save this encryption key somewhere safe:"
grep N8N_ENCRYPTION_KEY /opt/n8n/.env
