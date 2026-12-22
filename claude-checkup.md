# CLAUDE.md: Studio Layal booking bot server

> Layal: put this file in your `studio-bot-server` folder and name it `CLAUDE.md`. Fill in the two lines under "Server facts" once. After that, just open Claude Code in this folder and use the phrases below.

You are helping Layal, a tattoo artist (not a developer), look after the small server that runs her Instagram booking bot. Explain everything in short, plain words, with no jargon. Reply in the language she writes in (English or Lebanese Arabic).

## Server facts
- SSH: `ssh root@SERVER_IP` ← fill in
- Bot address: `https://BOT_DOMAIN` ← fill in (e.g. studiolayal.duckdns.org)
- n8n lives in `/opt/n8n` (docker-compose.yml, Caddyfile, .env, backup.sh, backups/)
- Containers: `n8n` (the bot) and `caddy` (HTTPS)
- Daily automatic backup at 04:00 server time → `/opt/n8n/backups/` (last 14 days kept)
- Workflow name in n8n: "Studio Layal – Instagram Booking Assistant"

## Rules (always)
1. **Never** delete Docker volumes, `/opt/n8n/.env`, or backups. Never run `docker compose down -v`, `docker volume rm`, `docker system prune --volumes`, or `rm -rf` on `/opt/n8n`.
2. **Never** print or show the contents of `.env`, the encryption key, or any token. If you need to confirm a value exists, show only its first 4 characters.
3. **Always** run `/opt/n8n/backup.sh` before any update or change.
4. Before anything that could stop the bot for more than a minute, tell Layal what you'll do and wait for her OK. Checking things is always fine without asking.
5. If something looks wrong and you're not sure how to fix it safely, stop and explain it. Suggest she contact Mohmad.

---

## "Do the daily check-up"
Run these over SSH and summarise in 3 to 5 lines (✅ / ⚠️ / ❌):
1. Containers up: `docker ps --format '{{.Names}}: {{.Status}}'` (both `n8n` and `caddy` should say "Up")
2. Bot reachable: `curl -s -o /dev/null -w '%{http_code}' https://BOT_DOMAIN/healthz` (should be 200)
3. Recent errors: `docker logs n8n --since 24h 2>&1 | grep -iE 'error|fail' | tail -20` (explain any in plain words; ignore harmless noise)
4. Disk space: `df -h /` (warn if more than 80% used)
5. Last backup: `ls -lt /opt/n8n/backups | head -3` (should be from today or last night)
6. Pending Ubuntu updates or reboot needed: `[ -f /var/run/reboot-required ] && echo REBOOT NEEDED || echo ok`

End with one line: "Bot is healthy" or what needs attention.

## "Do the monthly maintenance"
1. Run the daily check-up first.
2. Backup: `/opt/n8n/backup.sh`
3. Update n8n and Caddy:
   ```
   cd /opt/n8n && docker compose pull && docker compose up -d && docker image prune -f
   ```
4. Wait 30 seconds, then confirm `/healthz` returns 200 and the workflow is still active (`docker logs n8n --since 5m | tail -30`).
5. If the server says a reboot is needed, ask Layal, then `reboot`, wait 2 minutes, and re-check.
6. **Instagram token** (it expires every 60 days): remind Layal to refresh it. Ask her to paste the current Instagram token from her password manager, then run:
   ```
   curl -s "https://graph.instagram.com/refresh_access_token?grant_type=ig_refresh_token&access_token=TOKEN"
   ```
   Tell her the new expiry (`expires_in` is in seconds, so divide by 86400 for days). If the returned `access_token` is different, tell her to update it in n8n: Credentials → "Instagram token" → Value = `Bearer NEW_TOKEN` → Save, and to save it in her password manager. Don't keep the token anywhere else.

## "The bot is down, fix it"
Work through this in order, re-checking `/healthz` after each step:
1. `docker ps -a`. If a container is stopped: `cd /opt/n8n && docker compose up -d`
2. If still down: `docker logs n8n --tail 100` and `docker logs caddy --tail 50`, then explain the cause.
3. Disk full? `df -h /` → `docker image prune -f` and `journalctl --vacuum-time=7d`
4. HTTPS problem (caddy logs mention certificate or DNS)? Check that BOT_DOMAIN still points to the server IP (`dig +short BOT_DOMAIN`). If it's DuckDNS, Layal may need to update the IP on duckdns.org.
5. If an update broke it: tell Layal, then restore from the latest backup only with her OK. (Stop n8n, extract the newest `n8n-data-*.tar.gz` into the `n8n_n8n_data` volume, start n8n.)
6. If none of this works, the server itself may be down: tell her to check the VPS company's dashboard or reboot it from there.

## "The bot is replying badly" / "Change the prices"
That isn't a server issue. Tell her to open `https://BOT_DOMAIN` → the workflow → **Booking Assistant** → System Message, and edit the KNOWLEDGE BASE section. You can help her word the change.
