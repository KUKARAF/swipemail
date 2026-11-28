# SwipeMail

AI-powered, Tinder-style email triage for Gmail. Swipe through your inbox,
let an LLM sort mail into categories, train it when it's wrong, and reply
with AI assistance that can see your calendar.

[![Get it on Obtainium](https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png)](https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/kukaraf/swipemail)

New APKs are built and published to [Releases](https://github.com/kukaraf/swipemail/releases)
automatically on every push to `main` — add this repo in Obtainium to get updates.

## How it works

- **No OAuth.** Like Cleanfox, SwipeMail connects over IMAP/SMTP using a
  [Gmail App Password](https://support.google.com/accounts/answer/185833)
  (requires 2-Step Verification on your Google account). No Google
  verification/CASA process, full read/label/archive/send access.
- **Decision model.** Every new email is categorized (default categories:
  spam, sales pitch, friends, event, billing info, account info/new login,
  taxes, plus any categories learned from your swipe-left corrections) via a
  LiteLLM gateway. Default decision model is `mammoth-1`, a calibrated
  classifier reached through the gateway's Decisions API (`/v1/systemone`)
  rather than chat completions — fast and cheap, since it only returns a
  choice and confidence, no generated text. `qwen4-max` and `qwen3.6-27b` are
  one tap away as chat-completions alternates, or bring any model. A separate
  oversight agent (default `claude-haiku`) reasons about swipe-left
  corrections and learns rules for the decision model — it's a different
  model setting from the decision model, picked independently in Model
  Settings.
- **Swipe triage.** Right = trust the category. Left = tell the agent what
  it should have been. Up = turn this sender into a favorite contact or
  this email into an always-skipped "important topic".
- **AI replies.** The send button is a pill: 🧑 human reply or 🤖 AI reply.
  Tapping 🤖 swaps the pill to 👁 *read* (review the AI's draft first) or
  🏎 *YOLO* (send autonomously). The reply agent has tool access to your
  Android calendar to check availability and create events.

See [ARCHITECTURE.md](./ARCHITECTURE.md) for the full technical design.

## Development

```
flutter pub get
flutter run
```

Release builds are signed by a repo-managed keystore via CI secrets
(`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`). For local release builds, create `android/key.properties`
pointing at your own keystore (see `android/app/build.gradle.kts`).
