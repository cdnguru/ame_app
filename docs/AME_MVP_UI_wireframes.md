# AME MVP — UI Wireframes (Text / Spec)

Institutional, calm, self-serve. Primary = market deep-dive. Secondary = portfolio comparison.

## Global layout
- Left sidebar
  - Expansion Portfolio
  - Japan Pod
  - South Korea Pod
  - Deliverability
  - Settings
- Main content: single-column with tight sections (no marketing fluff)
- Typography: clean, minimal, neutral

---

## Screen: Expansion Portfolio (`/markets`)
Purpose: capital allocation overview across pods (JP/KR).

### Header
- Title: “Expansion Portfolio”
- Subtitle: “Compare signal confidence across active markets.”

### Table
Columns:
- Market (flag + name)
- Confidence (qualitative label)
- Trend (label)
- Enterprise Engagement (label)
- Trust Friction (label)
- Current Focus (short text)
- Actions (dropdown)
  - Intensify
  - Monitor
  - Pause
  - Archive

### Optional right rail (light)
- “Capital exposure” (high-level, no numbers unless expanded)
- “Next review” date suggestion (e.g., weekly)

---

## Screen: Create Market Pod (`/markets/new`) — Market Brief Wizard
3-step wizard, conversational, low field density.

### Step 1: Company context
Fields:
- Company name
- Website
- Vertical
- What you sell (1 sentence)
- Buyer persona
- Deal size range
- Current primary markets

### Step 2: Market selection
Cards:
- Japan
- South Korea

### Step 3: Intent + proof assets
Fields:
- Goal (Pipeline / Partner discovery / Brand / Validate demand)
- Timeline (30/60/90)
- Brand voice sample (optional)
- Proof assets toggles:
  - Japanese/Korean landing page exists
  - Local case study exists
  - Security/compliance proof (SOC2/ISO/etc.)
CTA: “Generate market intelligence”

After submit: status page “Analysis running” (progress text)

---

## Screen: Analyst Running (`/markets/[briefId]/analyzing`)
Purpose: premium “thinking” moment without long runtime dependency.

- Progress list (animated)
- Estimated completion window (no hard promises)
- Button: “Email me when ready” (default on)

---

## Screen: Market Pod Deep Dive (`/markets/[briefId]`)
This is the primary product view.

### Section 1: Market Status (top)
- Market name + flag
- Confidence Level: Building / Strengthening / Strong
- Trend: Increasing / Accelerating / Stable / Softening
- Enterprise Engagement: Emerging / Established
- Trust Friction: Elevated / Moderate / Low
- Current Focus: short sentence

Small expandable link: “View evidence details” (shows numeric confidence, inputs)

### Section 2: Signal Drivers (evidence)
Bullet cards:
- “What is driving confidence” (3–6 bullets)
- “What is limiting confidence” (3–6 bullets)

### Section 3: 30-Day Focus Plan
Card with:
- Recommended actions (4–6 items)
- Expected effect (qualitative)
- “Executive involvement trigger” (when to step in)

### Section 4: Market Intelligence (report)
Two-column (desktop):
- Left: Country boilerplate tabs
  - Hiring costs
  - Entity setup
  - Employment law
  - Sales cycle norms
  - Channels
  - Events calendar
  - Compliance
- Right: Generated intelligence tabs
  - Vertical scan
  - ICP fit
  - Messaging blueprint
  - Trust gap & assets

### Section 5: Signal Sprint (operations)
- Deliverability status badge (must be “Ready”)
- Prospect upload (CSV)
- Prospect list preview
- “Start Signal Sprint” button
- Sprint state + volume caps

### Section 6: Signals (supporting metrics)
- Positive engagement rate
- Reply mix (positive/deferral/negative)
- Meetings booked
- (Optional) Persona engagement breakdown
- (Optional) Account tier engagement

---

## Screen: Deliverability (`/deliverability`)
Purpose: protect customer domains and signal integrity.

### Panel: Domain status
- Domain
- Verified (Resend)
- SPF: OK / Missing
- DKIM: OK / Missing
- DMARC: Present / Missing
- Warm-up state: Day X, daily cap Y

CTA:
- “Add domain”
- “Re-check DNS”

### Panel: Sending identity
- Sender name
- Reply-to mailbox
- Physical address (required)
- Unsubscribe policy text (generated)

---

## Screen: Settings (`/settings`)
- Company profile
- Default sender identity
- Physical address
- Notification preferences
