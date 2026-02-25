# Suggested Repo Structure

.
├── app/                       # Next.js App Router
│   ├── (auth)/
│   ├── markets/
│   │   ├── page.tsx           # Portfolio
│   │   ├── new/               # Market Brief wizard
│   │   └── [briefId]/         # Market deep dive
│   ├── deliverability/
│   └── settings/
├── lib/
│   ├── supabase/              # client + server helpers
│   ├── resend/                # email sending helpers
│   ├── llm/                   # prompts + clients
│   ├── scoring/               # confidence model logic
│   └── csv/                   # import validation
├── worker/                    # LangGraph/queue worker (Render)
│   ├── jobs/
│   └── index.ts
├── supabase/
│   └── migrations/
│       └── 0001_ame_mvp.sql
├── docs/
│   ├── AME_MVP_build_checklist.md
│   ├── AME_MVP_UI_wireframes.md
│   └── AME_confidence_model.md
├── .env.example
└── README.md
