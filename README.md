# entity-stacking-skill

Audit brand trust signals across 40+ platforms, score entity strength, and draft consistent profile content. Browser-based, no paid APIs required.

## Capabilities

1. **Entity stacking audit** -- check presence across citation directories, social profiles, reference sites, press outlets, and PR mentions
2. **Signal scoring** -- 100-point scoring system with per-category breakdowns and letter grades
3. **Citation & NAP audit** -- verify local citation consistency across directories
4. **Profile content drafting** -- generate consistent descriptions and claim sheets for missing platforms
5. **Competitor comparison** -- side-by-side entity signal matrix with 1-3 competitors

## Installation

```bash
# Already installed if you're reading this. To verify:
ls -la ~/.claude/skills/entity-stacking/

# If not symlinked:
ln -sf ~/Projects/goog-signals-skill ~/.claude/skills/entity-stacking
```

## Dependencies

- `jq` -- `brew install jq`
- `curl` -- pre-installed on macOS/Linux

## Configuration

Set in `~/.claude/.env`:

```bash
ENTITY_STACKING_DEFAULT_SITE=https://yoursite.com
ENTITY_STACKING_RATE_LIMIT=2          # seconds between requests
ENTITY_STACKING_BROWSER_DELAY=8       # seconds between browser searches
ENTITY_STACKING_MAX_CHECKS=50         # max checks per session
```

## Usage

### Quick Commands

```bash
# Extract brand info
bash ~/.claude/skills/entity-stacking/scripts/extract-brand.sh --url "https://example.com"

# Check a specific platform
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh --brand "Acme Corp" --domain "acme.com" --platform yelp

# Check all citation platforms
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh --brand "Acme Corp" --domain "acme.com" --category citations --business-type local --city "Austin"

# Score results
bash ~/.claude/skills/entity-stacking/scripts/score-signals.sh --results-file results.json
```

### Workflows

Ask Claude:
- "Run an entity stacking audit for my brand"
- "Check my citation consistency"
- "Draft profiles for my missing platforms"
- "Compare my entity signals to [competitor]"

## Integration

If the `search-console` skill is configured, audits can pull brand query data for smarter analysis. The `link-builder` skill can find additional brand mention opportunities after identifying gaps.

## Project Structure

```
scripts/
  api.sh                # Shared utilities (env, rate limiting, curl wrappers)
  extract-brand.sh      # Extract brand info from a website
  check-platform.sh     # Check platform presence (direct URL, site search, browser search)
  build-search-query.sh # Build Google search URLs for browser-based checks
  score-signals.sh      # Score entity signal strength (100-point scale)

workflows/
  full-audit.md         # Complete entity stacking audit (10 steps)
  citation-audit.md     # Local citation & NAP consistency (5 steps)
  draft-profiles.md     # Profile content drafting (5 steps)
  competitor-comparison.md  # Competitor entity comparison (5 steps)

references/
  platform-registry.md     # Master database of 40+ platforms
  nap-guidelines.md        # NAP consistency rules and formatting
  entity-stacking-strategy.md  # Entity stacking domain expertise
  profile-templates.md     # Description templates by platform and length
```
