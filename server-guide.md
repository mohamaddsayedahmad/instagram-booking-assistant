# Self-Hosted Server Guide: Studio Layal Booking Bot

This puts n8n on Layal's own small server for about $5 to $7 a month. Layal's Claude handles the daily check-ups (see `claude-checkup.md`), and a free monitor emails her if the bot ever stops.

Files used: everything in the `server/` folder.

---

## Part 1: Rent the server (10 min)

1. Create an account with a VPS company, **in Layal's name and paid with her card**, so she owns it. Good options: **Hetzner** (cheapest, about €4 to €6 a month), **Hostinger**, or **DigitalOcean**.
2. Create a server with:
   - **Ubuntu 24.04**
   - The smallest plan with **2 GB RAM** or more
   - A location close to Lebanon (Germany or Finland is fine)
   - **Backups: ON** (usually about $1 to $2 a month extra). This is the safety net if the whole server breaks.
3. Under **SSH key**, paste the public key of the computer where Layal's Claude will run (see Part 5). You can add it later too.
4. Note the server's **IP address**, for example `91.98.12.34`.

---

## Part 2: Get a web address (10 min)

Meta only talks to secure `https://` addresses, so the server needs a name.

**Free option (DuckDNS):**
1. Go to duckdns.org and sign in with Layal's Google account.
2. Create a subdomain, e.g. `studiolayal` → `studiolayal.duckdns.org`.
3. Paste the server IP in the "current ip" box → **update ip**.

**Paid option (about $10 a year):** buy a domain (Namecheap, Cloudflare) and create an **A record** `bot` → server IP, giving you `bot.yourdomain.com`.

---

## Part 3: Install n8n (15 min)

1. On your computer, open a terminal (Windows: PowerShell) and connect:
   ```
   ssh root@SERVER_IP
   ```
2. Copy the `server/` files over. The simplest way is to run this from your own computer, in the folder that contains `server/`:
   ```
   scp -r server root@SERVER_IP:/root/
   ```
3. Back on the server, run:
   ```
   cd /root/server
   bash install.sh studiolayal.duckdns.org
   ```
   (use your own address). This installs Docker, turns on the firewall and automatic security updates, starts n8n with free HTTPS, and schedules a **daily backup at 4 AM**.
4. At the end it prints an **encryption key**. **Save it in Layal's password manager.** Without it, backups can't be restored.
5. Wait one minute, then open `https://studiolayal.duckdns.org`. Create the **n8n owner account** with Layal's email and a strong password.

> Tip: you can also ask Claude Code to do Part 3 for you once it has SSH access. Just say "follow server-guide.md Part 3".

---

## Part 4: Load the bot

In n8n: Workflows → **Import from File** → `tattoo-booking-bot.n8n.json`. Then continue with `setup-guide.md` from **Step 3**: Instagram, the Meta app, the 4 credentials, the webhook, and testing.

---

## Part 5: Give Layal's Claude access (one time, 10 min)

Layal's Claude does the check-ups through **Claude Code**, which is included in her Claude plan and runs in the Claude desktop app.

1. On Layal's computer, install the **Claude desktop app** and sign in.
2. Create a folder, e.g. `Documents/studio-bot-server`, and put `claude-checkup.md` inside it, **renamed to `CLAUDE.md`**. Claude reads it automatically every time she opens that folder.
3. Open Claude Code on that folder and say:
   > "Create an SSH key for this computer and show me the public key."
   
   Add that public key to the server: at the VPS company, under SSH keys, or by asking Claude to add it while you're logged in.
4. Test by saying: **"Do the daily check-up."** Claude connects to the server and reports back in plain words.

---

## Part 6: Free 24/7 alarm (5 min)

1. Go to **uptimerobot.com** → free account with Layal's email.
2. **Add New Monitor** → type **HTTP(s)** → URL: `https://studiolayal.duckdns.org/healthz` → interval: 5 minutes.
3. Alert contact: Layal's email (and the mobile app if she wants push notifications).

If the bot ever goes down, she gets an email within minutes, opens Claude and says: **"The bot is down, fix it."**

---

## What Layal does day to day

| When | What | How |
|---|---|---|
| Daily (or when she remembers) | Check-up | Opens Claude in the folder → "Do the daily check-up" |
| Monthly | Update n8n + refresh the Instagram token | "Do the monthly maintenance" |
| If UptimeRobot emails | Fix it | "The bot is down, fix it" |
| When prices or hours change | Edit the bot's knowledge | In n8n: Booking Assistant → System Message |

Claude Code can also run the daily check-up automatically on a schedule. Ask Claude "set this up to run every morning at 9" and it will explain the options available in her version of the app.
