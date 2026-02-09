---
name: entity-stacking
description: "Audit brand trust signals across 40+ platforms, score entity strength, identify gaps, and draft consistent profile content. Checks citations, social profiles, reference sites, press releases, and PR mentions."
---

## 1. Overview

The entity-stacking skill audits and builds brand trust signals across 40+ platforms:

1. **Entity stacking audit** -- check presence on citation directories, social platforms, reference sites, press outlets, and PR mentions
2. **Signal scoring** -- score brand entity strength on a 100-point scale with per-category breakdowns
3. **Citation & NAP audit** -- verify local citation consistency across directories
4. **Profile content drafting** -- generate consistent descriptions and NAP blocks for claiming missing profiles
5. **Competitor comparison** -- side-by-side entity signal comparison with 1-3 competitors

All scripts output JSON to stdout with diagnostic messages on stderr.

## 2. Setup

### Dependencies

- `jq` -- JSON processing (`brew install jq`)
- `curl` -- HTTP requests (pre-installed on macOS/Linux)

### Environment Variables

Set in `~/.claude/.env`:

| Variable | Default | Description |
|---|---|---|
| `ENTITY_STACKING_DEFAULT_SITE` | Falls back to `SEARCH_CONSOLE_DEFAULT_SITE` | Target site URL |
| `ENTITY_STACKING_RATE_LIMIT` | `2` | Seconds between curl requests |
| `ENTITY_STACKING_BROWSER_DELAY` | `8` | Seconds between browser searches |
| `ENTITY_STACKING_MAX_CHECKS` | `50` | Max platform checks per session |

## 3. Quick Operations

**Extract brand info from a website:**
```bash
bash ~/.claude/skills/entity-stacking/scripts/extract-brand.sh --url "https://example.com"
```

**Check a specific platform:**
```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh --brand "Acme Corp" --domain "acme.com" --platform yelp
```

**Check all platforms in a category:**
```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh --brand "Acme Corp" --domain "acme.com" --category citations --business-type local --city "Austin"
```

**Build a platform search query:**
```bash
bash ~/.claude/skills/entity-stacking/scripts/build-search-query.sh --brand "Acme Corp" --platform prnewswire
```

**Score audit results:**
```bash
bash ~/.claude/skills/entity-stacking/scripts/score-signals.sh --results-file results.json --business-type saas
```

## 4. Routing

| User says | Script / Workflow |
|---|---|
| "Run an entity stacking audit" / "check my trust signals" / "brand presence audit" | `workflows/full-audit.md` |
| "Check my citations" / "NAP audit" / "citation consistency" | `workflows/citation-audit.md` |
| "Draft profiles for missing platforms" / "help me claim profiles" | `workflows/draft-profiles.md` |
| "Compare my entity signals to competitors" / "how do I stack up against [competitor]?" | `workflows/competitor-comparison.md` |
| "Check if I'm on [platform]" / "am I listed on Yelp?" | `scripts/check-platform.sh --platform [PLATFORM]` |
| "Extract brand info from [URL]" | `scripts/extract-brand.sh --url [URL]` |
| "What platforms should I be on?" | Read `references/platform-registry.md` and filter by business type |
| "What is entity stacking?" / "how do trust signals work?" | Read `references/entity-stacking-strategy.md` |
| "Help me format my NAP" / "NAP consistency rules" | Read `references/nap-guidelines.md` |

**Disambiguation notes:**
- If the user says "audit" without specifying, ask: full audit (all categories) or citation-only?
- If business type is unclear, run extract-brand.sh first to detect it
- For "entity stacking" or "trust signals", default to `workflows/full-audit.md`
- For "where does my brand appear" or "check my citations", default to `workflows/full-audit.md`

## 5. Rate Limiting Guidelines

**Curl requests (scripts):**
- Default 2-second delay between requests (`ENTITY_STACKING_RATE_LIMIT`)
- Max 50 platform checks per session (`ENTITY_STACKING_MAX_CHECKS`)
- On HTTP 429/503: skip platform and log warning
- Warn user at 80% of check limit

**Google searches (Playwright/Chrome):**
- Max 10 Google searches per session
- 5-10 seconds between searches (vary the delay)
- If CAPTCHA appears, switch to Claude-in-Chrome
- Group press/PR searches using OR operators to reduce total searches

## 6. Browser Tool Selection

| Tool | Use For | Strengths |
|---|---|---|
| **curl** (via scripts) | Direct URL checks, site search parsing | Fast, reliable, ~70% of platforms |
| **Playwright MCP** (preferred) | Google site: searches, browser-only platforms | Headless, automated |
| **Claude-in-Chrome** (fallback) | When Playwright hits CAPTCHAs | Uses real browser session |

**Browser strategy:**
- Phase 1 (fast): curl-based checks for ~25 platforms. 2-second delays. ~1-2 min.
- Phase 2 (slower): Browser searches for ~10 platforms. 5-10 second delays. ~3-5 min.
- CAPTCHA fallback: Switch to Chrome, inform user.

## 7. Integration

### Search Console
If the search-console skill is configured, full-audit can pull brand query data:
```bash
bash ~/.claude/skills/search-console/scripts/gsc-performance.sh --dimensions query --days 90
```

### Link Builder
After identifying missing profiles, the link-builder skill can find additional brand mention opportunities.
