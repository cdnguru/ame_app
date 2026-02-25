# AME MVP (Japan + South Korea) — Local Dev + Deploy Guide

Institutional, self-serve expansion confidence system for founders/CEOs/CROs.

## What’s in this repo (suggested)
See `docs/` for product/engineering specs:
- `docs/AME_MVP_build_checklist.md`
- `docs/AME_MVP_UI_wireframes.md`
- `docs/AME_confidence_model.md`
- `supabase/migrations/0001_ame_mvp.sql`
- `.env.example`

---

## Prerequisites (accounts & keys)
You will need:
- Supabase project (Postgres + Auth)
- Vercel project (web app)
- Render service (worker)
- Upstash Redis (queue)
- Resend (sending domain + webhooks)
- OpenAI API key (copy/localization)
- Gemini API key (analysis)
- DeepL API key (translation assist)
- (Optional) LangSmith + Sentry

---

## 1) Local setup

### 1.1 Install dependencies
Use Node.js LTS.

```bash
npm install
```

### 1.2 Configure environment variables
Copy `.env.example` → `.env.local` and fill values:

```bash
cp .env.example .env.local
```

Minimum for web to boot (auth + read-only pages):
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` (server actions / API routes)
- `NEXT_PUBLIC_APP_URL`

For analyst + sprint execution you’ll also need:
- `UPSTASH_REDIS_REST_URL`
- `UPSTASH_REDIS_REST_TOKEN`
- `RESEND_API_KEY`
- `OPENAI_API_KEY`
- `GEMINI_API_KEY`
- `DEEPL_API_KEY`

---

## 2) Supabase schema

### Option A: Apply via Supabase SQL Editor (fastest)
1. Open Supabase → SQL Editor
2. Paste `supabase/migrations/0001_ame_mvp.sql`
3. Run

### Option B: Apply via Supabase CLI (optional)
If you use Supabase CLI, place migration in `supabase/migrations/` and run:

```bash
supabase db push
```

---

## 3) Run the web app locally

```bash
npm run dev
```

Open:
- http://localhost:3000

Recommended routes:
- `/login`
- `/markets`
- `/markets/new`
- `/deliverability`

---

## 4) Worker (Analyst + Send jobs)

### 4.1 Create Upstash Redis
Create a Redis database (REST enabled) and add its env vars.

### 4.2 Run worker locally (if implemented as Node process)
Example (adjust to your worker entrypoint):
```bash
node worker/index.js
```

> The worker should:
> - dequeue `ANALYST_RUN` jobs and produce `market_reports` + `sequences`
> - dequeue `SEND_STEP` jobs and send via Resend, updating `outbound_activity`

### 4.3 Deploy worker on Render
1. Create a new Web Service (or Background Worker)
2. Set build command:
   - `npm install`
3. Set start command:
   - `node worker/index.js` (or your chosen command)
4. Add env vars (same as `.env.local`, but production values)

---

## 5) Resend setup (deliverability gate)

### 5.1 Add sending domain
In Resend:
- Add a sending domain (recommend a subdomain like `mail.yourdomain.com`)
- Add DNS records for:
  - SPF
  - DKIM
  - DMARC (p=none is OK for MVP)

### 5.2 Webhooks
Create a webhook endpoint in the web app (recommended):
- `/api/webhooks/resend`

Events to subscribe to (as supported):
- delivered
- opened
- clicked (optional)
- bounced
- complained
- (reply/inbound if available)

Set:
- `RESEND_WEBHOOK_SECRET`

Verify webhook signatures in the handler.

---

## 6) Deploy on Vercel (web)

1. Import repo into Vercel
2. Set environment variables from `.env.example`
3. Deploy

**Important:** set:
- `NEXT_PUBLIC_APP_URL` to your Vercel production URL

---

## 7) Scheduled jobs (Signal Sprint dispatch + recompute)

### 7.1 Dispatch (send due activities)
Use Vercel Cron (recommended) to hit an endpoint like:
- `/api/cron/dispatch` every 5–10 minutes

### 7.2 Recompute confidence/trends
Use Vercel Cron or Render cron:
- `/api/cron/recompute` every 6 hours (or nightly)

---

## 8) Seed boilerplate (JP/KR)
Insert boilerplate into `country_boilerplate` for sections like:
- hiring_costs
- entity_setup
- employment_norms
- sales_cycle_norms
- channels
- events_calendar
- compliance

You can start with minimal content and expand over time.

---

## 9) Security & production notes
- RLS is enabled in the migration; keep all data access scoped to `auth.uid()`.
- Verify webhook signatures.
- Rate-limit public endpoints (webhooks + cron endpoints).
- Store provider `message_id` to map events back to `outbound_activity`.
- Enforce warm-up caps from `sending_domains.warmup_state_json`.

---

## 10) Next steps
- Implement UI flows in `docs/AME_MVP_UI_wireframes.md`
- Implement confidence model per `docs/AME_confidence_model.md`
- Follow build order in `docs/AME_MVP_build_checklist.md`
