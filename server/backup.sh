#!/usr/bin/env bash
# Daily backup of n8n (workflows, credentials, history). Keeps the last 14 days.
# Installed by install.sh as a daily cron job at 04:00 server time.
set -euo pipefail
BACKUP_DIR=/opt/n8n/backups
mkdir -p "$BACKUP_DIR"
STAMP=$(date +%Y-%m-%d_%H%M)
docker run --rm -v n8n_n8n_data:/data:ro -v "$BACKUP_DIR":/backup alpine \
  tar czf "/backup/n8n-data-$STAMP.tar.gz" -C /data .
cp /opt/n8n/.env "$BACKUP_DIR/env-$STAMP.bak"
chmod 600 "$BACKUP_DIR"/*
find "$BACKUP_DIR" -type f -mtime +14 -delete
echo "Backup done: $BACKUP_DIR/n8n-data-$STAMP.tar.gz"
