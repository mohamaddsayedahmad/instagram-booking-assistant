# Instagram Booking Assistant for a Tattoo Studio

An AI assistant that answers a tattoo studio's Instagram DMs, collects the details needed for a booking, and passes ready clients to the artist. Built for a real tattoo studio in Lebanon. To protect the client's privacy, the studio name, artist, location, hours, and prices in these files are made up. The workflow, prompts, and server files are the real work.

> **Status (December 2026):** built and being set up. Not live yet.

## Progress

- [x] Bot workflow, instructions, and knowledge base
- [x] Server files, setup guides, and 10 test conversations
- [x] Google Sheet for leads created
- [x] Instagram account set to Professional, with message access on
- [ ] Claude API key
- [ ] Server rented and n8n installed
- [ ] Workflow imported and tested with the 10 conversations
- [ ] Meta App Review, then go live

## What it does

- Replies in the client's own language: English, Lebanese Arabic, or Arabizi
- Answers common questions about styles, starting price, hours, deposit, and aftercare
- Collects the reference, placement, size, and budget with preferred dates
- Never gives a final price or confirms a slot. The artist does that
- Logs each complete lead in a Google Sheet and emails the artist

## How it works

```
Instagram DM -> n8n -> Claude writes the reply -> reply sent on Instagram
                                               -> complete lead -> Google Sheet -> email to the artist
```

**Built with:** n8n, Claude Haiku 5.5 (Anthropic API), Instagram API with Instagram Login, Google Sheets, Gmail, Docker, and Caddy.

## Design choices

- **The artist stays in control.** The bot collects details, but only the artist sets the final price and confirms the time.
- **Clear limits.** The bot gives no medical advice, takes no leads from under-18s, and says it is an assistant when asked.
- **Clean handoff.** The bot adds a hidden lead block to its last reply. The workflow removes it before the client sees it, then logs it.
- **Low running cost.** It is designed to run on one small server, with a spending limit on the AI account.
- **Easy to look after.** Backups are set to run every night, and the owner can ask Claude Code for a check-up in plain words.

## Testing so far

The message-handling code was tested with sample messages, and the server scripts were checked for errors. The full workflow has not run on a live server yet. The 10 conversations in `test-chats.md` are the next test.

## Files

| File | What it is |
|---|---|
| `tattoo-booking-bot.n8n.json` | The whole bot, as an n8n workflow to import |
| `system-prompt-and-knowledge-base.md` | Readable copy of the bot's instructions and studio facts |
| `setup-guide.md` | Setup from start to finish |
| `server-guide.md` and `server/` | Running n8n on a small server, with HTTPS and daily backups |
| `test-chats.md` | 10 test conversations to run before going live |
| `leads-sheet-template.xlsx` | Empty lead log |
| `claude-checkup.md` | Instructions for Claude Code to look after the server |

## Setup

Start with [setup-guide.md](setup-guide.md).

No keys or passwords are stored here. Add your own in n8n, and never commit a real `.env` file.
