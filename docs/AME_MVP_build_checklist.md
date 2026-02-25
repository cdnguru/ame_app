# AME MVP — Engineering Build Checklist (Japan + South Korea)

This checklist is ordered to support a clean, incremental build with deployable milestones.

## 0. Repo + tooling
- [ ] Create GitHub repo (e.g., `ame-mvp`)
- [ ] Add Next.js app scaffold (App Router) with Tailwind + shadcn/ui
- [ ] Add linting + formatting
  - [ ] ESLint
  - [ ] Prettier
- [ ] Add CI workflow
  - [ ] `npm ci`
  - [ ] `npm run lint`
  - [ ] `npm run test` (optional MVP)
  - [ ] `npm run build`

## 1. Supabase foundation
- [ ] Create Supabase project
- [ ] Apply schema migration: `supabase/migrations/0001_ame_mvp.sql`
- [ ] Enable Auth (email/password)
- [ ] Configure RLS policies (included in migration)
- [ ] Add Storage bucket (optional, for uploaded brand voice docs)
- [ ] Seed `country_boilerplate` for JP/KR

## 2. Vercel deployment
- [ ] Connect repo to Vercel
- [ ] Configure environment variables from `.env.example`
- [ ] Deploy baseline app (auth + empty shell pages)

## 3. Core UX skeleton
- [ ] Pages / routes (App Router)
  - [ ] `/login`, `/signup`
  - [ ] `/markets` (portfolio view)
  - [ ] `/markets/[briefId]` (deep-dive market pod)
  - [ ] `/markets/new` (Market Brief wizard)
  - [ ] `/deliverability` (domain setup status)
- [ ] Layout + navigation
  - [ ] Left nav: Portfolio / Market Pods / Deliverability / Settings
  - [ ] Primary view = Market Pod deep-dive

## 4. Market Brief wizard (Stage 1)
- [ ] Screen 1: Company context
- [ ] Screen 2: Market selection (JP/KR cards)
- [ ] Screen 3: Campaign intent + proof assets toggles
- [ ] Submit creates `market_briefs` row with status `submitted`
- [ ] Immediately enqueue Analyst job (Upstash)

## 5. Queue + worker (Upstash + Render)
- [ ] Create Upstash Redis instance
- [ ] Implement queue wrapper
  - [ ] Enqueue `ANALYST_RUN` with `brief_id`
  - [ ] Enqueue `SEND_STEP` with `activity_id`
- [ ] Deploy worker (Render)
  - [ ] Job handler: analyst run
  - [ ] Job handler: send step

## 6. Analyst Engine (Stage 2)
- [ ] Load brief + boilerplate
- [ ] Run LLM tasks (Gemini Flash + GPT-4o mini)
  - [ ] Vertical market scan
  - [ ] ICP fit analysis (JSON)
  - [ ] Messaging blueprint (JSON)
  - [ ] Trust friction + asset gaps (JSON)
  - [ ] Sequence generation (6 steps)
  - [ ] Draft 30-day focus plan (JSON/text)
- [ ] Compute initial Confidence Index + qualitative labels
- [ ] Persist `market_reports`, `sequences`
- [ ] Update `market_briefs.status = report_ready`
- [ ] Send email notification (Resend transactional)

## 7. Market Intelligence Report UI (Stage 3)
- [ ] Deep-dive view shows:
  - [ ] Confidence Level (qualitative) + Trend
  - [ ] Enterprise engagement state
  - [ ] Trust friction state
  - [ ] Signal drivers
  - [ ] Risk & friction
  - [ ] 30-day focus plan
- [ ] Render boilerplate panels (static)
- [ ] Render generated panels (LLM output)

## 8. Deliverability gate (mandatory)
- [ ] Resend domain add + verify flow (UI)
- [ ] DNS check API endpoint (SPF/DKIM/DMARC presence)
- [ ] Store status in `sending_domains`
- [ ] Block campaign start until:
  - [ ] Domain verified
  - [ ] SPF OK
  - [ ] DKIM OK
  - [ ] DMARC present
  - [ ] Physical address configured (settings)

## 9. Prospect intake (CSV)
- [ ] CSV upload UI in Market Pod
- [ ] Validate columns: company_name, contact_name, email, title (optional), linkedin_url (optional)
- [ ] Insert into `prospects`
- [ ] Assign to brief_id, default `status = pending`

## 10. Signal Sprint (Stage 4)
- [ ] Start sprint button (gated by deliverability + prospects)
- [ ] Create `outbound_activity` rows for each prospect + step schedule
- [ ] Enforce warmup caps per day via `sending_domains.warmup_state`
- [ ] Cron (Vercel) triggers dispatch cycle every N minutes
  - [ ] Select due activities
  - [ ] Enqueue SEND_STEP jobs

## 11. Email sending + tracking
- [ ] Resend send implementation with:
  - [ ] Unsubscribe link
  - [ ] Sender identity + address
  - [ ] Message-ID mapping to activity id
- [ ] Resend webhooks:
  - [ ] delivered
  - [ ] opened
  - [ ] clicked (optional)
  - [ ] replied (if supported) or inbound parsing
  - [ ] bounced
  - [ ] complained
- [ ] Update `outbound_activity` + `prospects` statuses

## 12. Reply classification (lightweight MVP)
- [ ] Rule-based classification first (language-aware patterns)
- [ ] Optional LLM fallback for ambiguous replies
- [ ] Store:
  - [ ] reply_classification (positive/neutral/deferral/negative)
  - [ ] reply_summary (short)

## 13. Confidence + trend recomputation
- [ ] Nightly job (or every 6 hours) to recompute:
  - [ ] Confidence Index
  - [ ] Confidence Level label
  - [ ] Trend state (14-day delta)
  - [ ] Enterprise engagement label
  - [ ] Trust friction trend (if modeled)
- [ ] Persist into `readiness_scores` and/or `market_reports` latest snapshot

## 14. Expansion Portfolio view
- [ ] Table comparing JP vs KR:
  - [ ] Confidence label
  - [ ] Trend label
  - [ ] Enterprise engagement label
  - [ ] Allocation focus
- [ ] Actions:
  - [ ] Intensify pod
  - [ ] Monitor pod
  - [ ] Pause pod
  - [ ] Archive pod

## 15. Observability + QA
- [ ] LangSmith tracing on worker
- [ ] Sentry on web + worker
- [ ] Admin/debug pages (dev only)
  - [ ] View raw LLM outputs
  - [ ] View outbound queue + warmup state
- [ ] Security pass
  - [ ] RLS checks
  - [ ] Webhook signature verification
  - [ ] Rate limits on public endpoints

## 16. Release readiness
- [ ] Seed boilerplate complete (JP/KR all sections)
- [ ] End-to-end test: create brief → report → upload prospects → start sprint → tracking events → dashboard updates
- [ ] Native copy review checklist (JP/KR)
