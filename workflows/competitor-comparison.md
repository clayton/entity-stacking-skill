# Workflow: Entity Signal Comparison

Compare brand trust signals against 1-3 competitors to identify relative strengths and gaps.

## When to Use

When a user wants to see how their brand's entity signals compare to competitors. Useful for prioritizing which platforms to claim first based on competitive advantage. Estimated time: 20-40 minutes (depends on number of competitors).

## Limits

- Max 3 competitors
- Abbreviated checks: direct_url and site_search only (skip browser_search for speed)
- Max 30 total checks per competitor
- Total Google searches: 0 (curl only for speed)

## Steps

### Step 1: Gather Inputs

From user:
- Their brand name and domain
- 1-3 competitor brand names and domains

### Step 2: Run User's Audit

If a full audit was already completed, reuse those results. Otherwise run an abbreviated audit:

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[USER BRAND]" --domain "[USER DOMAIN]" \
  --category citations --business-type "[TYPE]"
```

Repeat for social and reference categories. Skip press and PR (requires browser searches).

### Step 3: Run Competitor Audits

For each competitor:

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[COMPETITOR]" --domain "[COMP DOMAIN]" \
  --category citations --business-type "[TYPE]"
```

Repeat for social and reference categories.

### Step 4: Score All Brands

```bash
bash ~/.claude/skills/entity-stacking/scripts/score-signals.sh \
  --results-file /tmp/entity-[brand-slug]-results.json --business-type "[TYPE]"
```

Run for user and each competitor.

### Step 5: Present Comparison Matrix

**Entity Signal Comparison**

| Platform | [User Brand] | [Competitor 1] | [Competitor 2] | [Competitor 3] |
|---|---|---|---|---|
| **Citations** | | | | |
| Yelp | Found | Found | Missing | Found |
| BBB | Missing | Found | Found | Missing |
| ... | ... | ... | ... | ... |
| **Social** | | | | |
| LinkedIn | Found | Found | Found | Found |
| ... | ... | ... | ... | ... |
| **Reference** | | | | |
| ... | ... | ... | ... | ... |

**Score Comparison:**

| Metric | [User] | [Comp 1] | [Comp 2] | [Comp 3] |
|---|---|---|---|---|
| Citations | X/25 | X/25 | X/25 | X/25 |
| Social | X/25 | X/25 | X/25 | X/25 |
| Reference | X/25 | X/25 | X/25 | X/25 |
| **Total** | **X/75** | **X/75** | **X/75** | **X/75** |

(Note: /75 not /100 because press and PR skipped in comparison mode)

**Competitive Gaps:**
Platforms where ALL competitors have presence but user doesn't (highest priority):
1. [Platform] -- [All 3 competitors present]
2. ...

**Competitive Advantages:**
Platforms where user has presence but competitors don't:
1. [Platform] -- [0/3 competitors present]
2. ...

**Recommendations:**
1. Prioritize claiming platforms where all competitors are present (table stakes)
2. Maintain advantages on platforms where competitors are absent
3. Consider full audit with press/PR checks for deeper analysis
