# SwipeMail Architecture

On-device-only Flutter (Android-only) AI email triage client. No backend server —
the app talks directly to Gmail over IMAP/SMTP and to a LiteLLM gateway for model
inference. Inspired by Cleanfox (swipe-to-triage) + Tinder (gesture model).

## Why no OAuth

Gmail API scopes needed for label/archive/send (`gmail.modify`) are "Restricted"
and require Google's CASA security assessment + verification before scaling past
100 test users. Cleanfox avoids this entirely by using **IMAP/SMTP with a Gmail
App Password** (requires the user to enable 2FA and generate an app password).
We replicate that: no OAuth, no Google verification, full read/label/move/send
capability from day one.

## State management

**Riverpod** (`flutter_riverpod`). Providers are organized per feature folder
(see below); each feature exposes a `*Provider` plus its repository.

## Local persistence

**Drift** (sqlite) stores:
- `accounts` — email, IMAP/SMTP host+port, app password (reference into secure storage, not the raw secret)
- `messages` — cached IMAP message metadata + category + confidence + llm model used
- `categories` — the fixed default set (spam, sales_pitch, friends, event, billing_info, account_info, taxes) plus user-defined important topics
- `topics` — user-created important topics: name, trigger description, `active` bool, `archived_at`
- `favorite_contacts` — email address, display name, bias category
- `prompt_adjustments` — learned few-shot corrections from swipe-left "what should this be instead" flow, keyed by category/topic
- `llm_models` — featured + custom model entries, which one is default

Secrets (Gmail app password, LiteLLM API key) never go in Drift — only
`flutter_secure_storage` (Android Keystore-backed).

## Module layout (`lib/`)

```
lib/
  main.dart
  app/                      # app shell, router, theme
  core/
    db/                     # drift database + daos
    secure_storage/         # secrets wrapper
  mail/
    imap_smtp_client.dart   # enough_mail wrapper: fetch, move/label, send
    account_setup/          # onboarding screens (email + app password)
    models/                 # Message, Thread, MailAccount
  llm/
    litellm_client.dart     # dio client against https://litellm.osmosis.page
                             # (chat completions + Decisions API /v1/systemone)
    model_registry.dart     # default mammoth-1 (decision, via Decisions API) + claude-haiku (oversight) + qwen4-max/qwen3.6-27b alternates + custom entry
    categorization_agent.dart  # prompt -> category decision
    reply_agent.dart        # AI draft reply, agentic tool-calling
    calendar_tool.dart      # tool definitions exposed to reply_agent (read/create events)
    prompt_tweak_agent.dart # swipe-left correction flow
  triage/
    swipe_deck/             # flutter_card_swiper based UI
    topics/                 # important topics CRUD + active/archived toggle
    favorites/              # favorite contacts CRUD
  client/                   # full email client screens: inbox, thread, compose, search, folders
  calendar/
    calendar_service.dart   # device_calendar wrapper, permission handling
```

## Categorization flow

1. New message fetched over IMAP → `categorization_agent` builds a prompt from:
   fixed categories, user's active important topics (always short-circuit match
   first — skip LLM entirely while a topic is active), favorite contacts (bias
   to `friends` or user-chosen category), and any `prompt_adjustments` learned
   from prior corrections.
2. Decision call via `litellm_client` using the decision model (default
   `mammoth-1`, a calibrated classifier reached through the Decisions API,
   `POST /v1/systemone` — distinct from the OpenAI-compatible chat
   completions endpoint used by other models; `options`/`criteria` passed to
   it are the fixed categories plus any categories already learned via
   `prompt_adjustments`). Users can switch to `alibaba/qwen4-max` or
   `qwen3.6-27b` (chat-completions models) or any custom model instead.
3. Result (category + confidence) stored on the message row, surfaced in the
   swipe deck.

## Swipe gestures (triage deck)

- **Right** — trust the decision model's category as-is (archives/labels accordingly).
- **Left** — opens `prompt_tweak_agent`: asks "What should this email be
  instead?", stores the correction in `prompt_adjustments`, re-labels the message.
- **Up** — prompts to create a favorite contact (from sender) or an important
  topic (from subject/content), which the active message is immediately
  attached to.

## AI reply (pill button)

Reply bar send control is a two-state pill:
- Default: **🧑 reply | 🤖 reply**
- After tapping 🤖: pill becomes **👁 read | 🏎 YOLO**
  - **read** — `reply_agent` drafts the reply, shown for user approval before send.
  - **YOLO** — `reply_agent` drafts and sends autonomously.

`reply_agent` is agentic: it gets tool definitions for calendar read/create
(via `calendar_tool.dart` → `calendar_service.dart` → Android CalendarContract
through the `device_calendar` plugin) so it can check availability or create
events when drafting replies about meetings.

## CI/CD

GitHub Actions on push to `main`: `flutter build apk --release`, create a
GitHub Release tagged from `pubspec.yaml` version, attach the APK. README has
an "Get it on Obtainium" button pointing at the GitHub releases feed (Obtainium
natively supports GitHub Releases as a source — no F-Droid repo needed).
