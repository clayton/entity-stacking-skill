# Workflow: Complete Entity Stacking Audit

Full audit of brand presence across 40+ platforms with scoring and gap analysis.

## When to Use

When user wants comprehensive audit of their brand's trust signals across all platform categories. Estimated time: 15-30 minutes.

## Per-Category Caps

| Category | Max Platforms to Check |
|---|---|
| Citations | 14 |
| Social | 8 |
| Reference | 9 |
| Press | 4 (Google searches) |
| PR/Mentions | 4 (Google searches) |

Total Google searches: max 10 across press + PR categories.

## Steps

### Step 1: Gather Context

Collect from user:
- Website URL
- Brand name (confirm exact spelling and legal name)
- Primary city/state (for local businesses)
- Any known alternate names or former names

### Step 2: Extract Brand Information

```bash
bash ~/.claude/skills/entity-stacking/scripts/extract-brand.sh --url "[URL]"
```

Review output. Confirm brand_name, business_type, and NAP with user.

### Step 3: Confirm Business Type

Present detected business type to user:
- Local: focus on citations, local directories
- SaaS: focus on reference sites, tech platforms
- Hybrid: check everything

If business type is "unknown", ask user to clarify.

### Step 4: Check Citation Platforms

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category citations --business-type "[TYPE]" --city "[CITY]"
```

Review results. Note any NAP inconsistencies for later.

### Step 5: Check Social Platforms

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category social --business-type "[TYPE]"
```

### Step 6: Check Reference Platforms

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category reference --business-type "[TYPE]"
```

### Step 7: Check Press Platforms

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category press --business-type "[TYPE]"
```

These use browser searches. Use Playwright, fall back to Chrome on CAPTCHA.

### Step 8: Check PR/Mentions

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category pr --business-type "[TYPE]"
```

### Step 9: Score Results

Combine all JSON results into a single file, then:

```bash
bash ~/.claude/skills/entity-stacking/scripts/score-signals.sh \
  --results-file /tmp/entity-stacking-results.json \
  --business-type "[TYPE]"
```

### Step 10: Present Entity Stacking Scorecard

**Brand:** [NAME]
**Business Type:** [TYPE]
**Overall Score:** [SCORE]/100 (Grade: [A/B/C/D/F])

| Category | Score | Found | Missing | Key Gaps |
|---|---|---|---|---|
| Citations | X/25 | [list] | [list] | [top 3 to claim] |
| Social | X/25 | [list] | [list] | [top 3 to claim] |
| Reference | X/25 | [list] | [list] | [top 3 to claim] |
| Press | X/15 | [list] | [list] | [recommendation] |
| PR/Mentions | X/10 | [list] | [list] | [recommendation] |
| NAP Bonus | X/5 | | | |

**NAP Consistency:**
Flag any inconsistencies found across platforms (different phone numbers, address variations, name spelling differences).

**Priority Action List (sorted by weight):**
1. [Platform] -- [Category] -- [Weight]pts -- [Claim URL]
2. ...

**Recommended Next Steps:**
1. Claim top 5 missing high-weight profiles this week
2. Run `draft-profiles` workflow to generate consistent profile content
3. Fix any NAP inconsistencies on existing profiles
4. Consider press release for missing press signals
5. Re-audit in 90 days

Offer: "Would you like me to draft profile content for the missing platforms?"
