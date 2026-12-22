# Studio Layal Instagram Booking Bot: Setup and Handover Guide (n8n)

The bot runs **only in @studio.layal.example's Instagram DMs** and only handles appointment bookings. Layal's WhatsApp is not touched.

**Files in this folder**
- `tattoo-booking-bot.n8n.json`: the whole bot as one n8n workflow. Import it with n8n → Workflows → Import from File.
- `leads-sheet-template.xlsx`: the lead log. Upload it to Layal's Google Drive and open it as a Google Sheet.
- `system-prompt-and-knowledge-base.md`: the bot's instructions, readable copy. They're already built into the workflow.
- `test-chats.md`: the 10 test conversations to run before going live.
- `server-guide.md` + `server/`: putting n8n on Layal's own server.
- `claude-checkup.md`: the instructions for Layal's Claude to look after the server (becomes `CLAUDE.md`).

---

## How it works

```
Client sends a DM to @studio.layal.example
        ↓
n8n receives it
        ↓
Claude (Layal's API key) writes the reply, remembering the last 20 messages with that client
        ↓
Reply sent in the same Instagram chat
        ↓  (only once all 4 details are collected: reference, placement, size, budget + dates)
Lead added to the Google Sheet  →  email alert to Layal (shows as a phone notification in the Gmail app)
```

---

## Monthly cost

| Part | Option | Cost |
|---|---|---|
| n8n | Layal's own server (VPS) + server backups | about $6 to $9 a month in total, unlimited messages |
| Web address | DuckDNS (free) or your own domain | free, or about $10 a year |
| 24/7 alarm | UptimeRobot | free |
| Instagram | Meta Instagram API | free |
| Claude | Layal's Anthropic API key, using Claude Haiku 5.5 | pay as you go. Expect a few dollars a month at small-studio volume, and set a spending limit (step 1). |
| Google Sheets + Gmail | Layal's Google account | free |

You don't need ManyChat, Agentive, 360dialog or the WhatsApp API.

---

## Step 1: Layal's Claude (do this together with Layal)

**Important:** Layal's Claude subscription on claude.ai (Pro or Max) **cannot** power n8n by itself. Bots like this use the **Claude API**, which is billed separately through the Claude Console. She can sign in with the same email she uses for Claude.

1. Layal goes to **console.anthropic.com** and signs in with her Claude email.
2. **Billing:** she adds a card and buys a small amount of credit to start ($10 is plenty for testing).
3. **Limits:** she sets a monthly spend limit (e.g. $15) so costs can never surprise her.
4. **API Keys → Create Key**, named `n8n-booking-bot`. She copies the key, which starts with `sk-ant-`.
5. In n8n, open the **Claude (Layal's API key)** node → Credential → *Create new* → paste the key → Save.

👉 It's best if Layal pastes the key into n8n herself, or sends it to you privately and you delete the message afterwards. Never post it in a group chat or a screenshot. If it ever leaks, she deletes it in the Console and makes a new one. The bot runs on her account and her bill, and she can switch it off at any time.

---

## Step 2: Get n8n running (own server)

Follow **`server-guide.md`**. It covers renting the server, a free web address, a 15-minute install, Layal's Claude check-ups, and a free 24/7 alarm. When n8n is open in your browser, come back here.

Then: Workflows → **Import from File** → choose `tattoo-booking-bot.n8n.json`.

---

## Step 3: Prepare the Instagram account

**No Facebook Page needed.** The bot uses Meta's "Instagram API with Instagram Login", which works without a Facebook Page linked to the account. When Meta offers "Facebook Login" or asks to connect a Page, skip it and choose the Instagram login option.

1. @studio.layal.example must be a **Professional account** (Business or Creator). In the Instagram app: Settings → Account type and tools.
2. In the Instagram app: Settings → Messages and story replies → Message controls → **Connected tools → Allow access to messages**: ON.

---

## Step 4: Meta app

1. Go to **developers.facebook.com** → My Apps → Create App → type **Business**.
2. **Add product → Instagram** → "API setup with Instagram login".
3. **Generate access token** → log in as @studio.layal.example → copy the token.
4. Note the **App ID** and **App Secret** (App settings → Basic). You'll need these for App Review later.

### Credentials to create in n8n

| n8n node | Credential type | What to paste |
|---|---|---|
| Reply on Instagram | Header Auth | Name: `Authorization`, Value: `Bearer <Instagram token>` |
| Claude (Layal's API key) | Anthropic | Layal's `sk-ant-…` key (Step 1) |
| Log Lead to Sheet | Google Sheets OAuth2 | Sign in with Layal's Google account |
| Email Layal | Gmail OAuth2 | Same Google account |

### Fill in the placeholders

- **Log Lead to Sheet:** paste the Google Sheet URL. The tab must be named `Leads`, as in the template.
- **Email Layal:** replace `PASTE_ARTIST_EMAIL` with her email.
- **Token OK?:** change `studiolayal-verify-CHANGE-ME` to any secret word.

### Connect the webhook

1. **Activate** the workflow in n8n.
2. In the Meta app → Instagram → **Configure webhooks**:
   - Callback URL: the **Production URL** shown in the *Instagram Messages (POST)* node (ends in `/webhook/studio-ig`)
   - Verify token: the secret word from *Token OK?*
   - Click **Verify and save**, then subscribe to the **messages** field.

---

## Step 5: Test, then go live

1. While the Meta app is in **Development mode**, the bot only answers Instagram accounts added as testers (App roles → Roles → Instagram testers). Add your own account.
2. Run the 10 conversations in `test-chats.md`. To fix a weak reply, edit **Booking Assistant → System Message**.
3. Check that a completed lead shows up in the Sheet and that Layal gets the email.
4. Submit **App Review** for `instagram_business_manage_messages`, with a short screen recording of the bot replying. Then switch the app to **Live** so every client gets replies.
5. The bot only replies to people who message first. It never sends cold DMs.

---

## Day-to-day

- **Change prices, hours or policies:** open the workflow → *Booking Assistant* → System Message → edit the KNOWLEDGE BASE section → Save.
- **Layal wants to reply herself:** she can answer in the Instagram app as usual. In v1 the bot keeps replying too. A "pause the bot for this client" switch is a planned next step.
- **Instagram's 24-hour rule:** the bot can only reply within 24 hours of the client's last message. That's no problem for live chats.
- **Memory:** the bot remembers the last 20 messages per client. If n8n restarts, it forgets older chats. That's fine for v1.
- **Server care:** Layal's Claude does daily check-ups and monthly updates, and the monthly routine includes refreshing the Instagram token (it expires every 60 days). See `claude-checkup.md`.
- **Switching the AI off:** deactivate the workflow in n8n, or Layal deletes the API key in her Console.
