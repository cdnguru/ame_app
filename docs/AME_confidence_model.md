# AME MVP — Confidence & Maturity Logic (Spec)

## Overview
AME computes an internal Confidence Index (0–100) and exposes qualitative Confidence Levels + Trend labels.

Confidence Index drives:
- Market status summary
- 30-day focus plan emphasis
- Portfolio allocation recommendations

This logic is deterministic and transparent (institutional). LLM is used only to explain and to draft recommended actions.

---

## Inputs (per market brief, rolling window)
Use a rolling 30-day window for rates and a 14-day window for trends.

### Raw metrics
- `prospects_contacted`
- `emails_sent`
- `opens`
- `replies_total`
- `replies_positive`
- `replies_deferral`
- `replies_negative`
- `meetings_booked`
- `enterprise_engagement_count` (accounts classified as enterprise-tier)
- `senior_persona_engagement_count` (optional if title classification exists)
- `repeat_engagement_count` (same account replied twice or replied + meeting)

### Trust friction (qualitative)
- `trust_friction_level` in {Low, Moderate, Elevated}
- `trust_asset_gap_count` number of missing assets (landing page, case study, certifications, local presence indicators)

---

## Derived rates
- `reply_rate = replies_total / prospects_contacted`
- `positive_reply_pct = replies_positive / max(replies_total, 1)`
- `meeting_rate = meetings_booked / prospects_contacted`
- `enterprise_share = enterprise_engagement_count / max(replies_total, 1)`

---

## Normalization functions (suggested)
Clamp each component score to 0..100.

Example helper:
- `score_linear(x, low, high)` maps x<=low -> 0, x>=high -> 100, else linear in between.

Recommended bounds (tune later):
- meeting_rate: low=0.01, high=0.05  (1% to 5%)
- positive_reply_pct: low=0.30, high=0.70
- reply_rate: low=0.03, high=0.10
- enterprise_engagement_count: low=1, high=5
- repeat_engagement_count: low=1, high=4

Trust friction reduction is modeled as improving status or reducing gap count over time.

---

## Confidence Index (0–100)

Weights:
- Meeting Rate: 30%
- Qualified Engagement Depth: 20%
- Enterprise Participation: 20%
- Persona Alignment: 15%
- Sustained Engagement / Momentum: 10%
- Trust Friction Reduction: 5%

### Component definitions
1) Meeting Rate Score
- `S_meet = score_linear(meeting_rate, 0.01, 0.05)`

2) Qualified Engagement Depth Score
- `S_depth = 0.6 * score_linear(reply_rate, 0.03, 0.10) + 0.4 * score_linear(positive_reply_pct, 0.30, 0.70)`

3) Enterprise Participation Score
- `S_ent = 0.6 * score_linear(enterprise_engagement_count, 1, 5) + 0.4 * score_linear(enterprise_share, 0.10, 0.50)`

4) Persona Alignment Score (MVP)
- If persona tagging exists, compute % of positive replies matching target persona.
- Else proxy with seniority if title exists.
- `S_persona = score_linear(senior_persona_engagement_count, 1, 5)` or default 50 if unknown.

5) Sustained Engagement / Momentum Score
- `S_momentum = score_linear(repeat_engagement_count, 1, 4)`
- Trend state is separately computed below.

6) Trust Friction Reduction Score
- Start from baseline: friction High reduces score.
- Improvement over last 30 days increases score.
- MVP approximation:
  - `base = {Low: 80, Moderate: 50, Elevated: 20}[trust_friction_level]`
  - `gap_penalty = min(trust_asset_gap_count * 10, 50)`
  - `S_trust = clamp(base - gap_penalty, 0, 100)`
  - If gap count decreased since prior snapshot, add +10 (cap 100).

### Final index
- `ConfidenceIndex = 0.30*S_meet + 0.20*S_depth + 0.20*S_ent + 0.15*S_persona + 0.10*S_momentum + 0.05*S_trust`
- Round to int, clamp 0..100

---

## Confidence Level (qualitative)
Map index to label:
- 0–39: Early
- 40–59: Building
- 60–74: Strengthening
- 75–89: Strong
- 90–100: High

UI shows label primarily, numeric secondary.

---

## Trend State (qualitative)
Compute using 14-day rolling delta of ConfidenceIndex.

Let:
- `delta = ConfidenceIndex_today - ConfidenceIndex_14d_ago`

Map:
- delta <= -5: Softening
- -4..+4: Stable
- +5..+9: Increasing
- +10..+15: Accelerating
- >= +16: Accelerating (cap)

If insufficient history, default to Emerging.

---

## Enterprise Engagement Label
Based on meetings + enterprise count:
- Established: enterprise_engagement_count >= 3 OR meetings_booked >= 2 (enterprise-tier)
- Emerging: enterprise_engagement_count in {1,2} OR meetings_booked == 1
- Limited: 0

---

## Allocation Focus (Portfolio)
Based on confidence + trend + trust friction:

Rules (MVP):
- If ConfidenceLevel in {Strong, High} and Trend in {Increasing, Accelerating} -> "Prepare Capital Deployment"
- If ConfidenceLevel in {Building, Strengthening} -> "Continue Activation"
- If ConfidenceLevel == Early and Trend in {Stable, Softening} -> "Reduce Intensity / Recalibrate"
- If TrustFriction == Elevated and ConfidenceLevel < Strong -> "Invest in Trust Assets"

---

## 30-Day Focus Plan (action generation)
Use rules to choose 4–6 actions; then allow LLM to draft executive-friendly wording.

Action buckets:
- Activation intensity
- ICP/persona adjustment
- Trust asset creation
- Partner exploration (optional)
- Executive engagement triggers
- Deliverability safeguards

MVP: deterministic action selection + LLM phrasing.
