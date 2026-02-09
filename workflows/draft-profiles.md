# Workflow: Profile Content Drafting

Generate consistent, platform-optimized profile content for missing trust signal platforms.

## When to Use

After running a full audit or citation audit, when the user wants to fill gaps by claiming new profiles. Generates all the content needed to create consistent profiles across platforms.

## Steps

### Step 1: Gather Brand Brief

If extract-brand.sh was already run, use that data. Otherwise:

```bash
bash ~/.claude/skills/entity-stacking/scripts/extract-brand.sh --url "[URL]"
```

Ask user to confirm/supplement:
- Brand name (legal and display)
- One-sentence elevator pitch
- Core products/services (3-5)
- Target audience
- Key differentiators
- Founded year
- Headquarters location
- Team size range

### Step 2: Generate Description Variants

Create description variants optimized for different length requirements:

| Variant | Length | Use On |
|---|---|---|
| Micro | 50 chars | Twitter/X bio supplements, taglines |
| Short | 160 chars | Meta descriptions, X bio, Instagram bio |
| Medium | 300 chars | LinkedIn summary, Facebook about |
| Long | 500 chars | Crunchbase, G2, detailed bios |
| Full | ~150 words | Yelp, BBB, company pages |
| Wikipedia-ready | ~200 words | Wikipedia (neutral, third-person, sourced) |

Guidelines per variant:
- Micro: action verb + value proposition + audience
- Short: what + for whom + key differentiator
- Medium: expand Short with 2-3 specific capabilities
- Long: full value prop with social proof element
- Full: comprehensive but scannable, include founding year and location
- Wikipedia: encyclopedic tone, third person, no marketing language, cite sources

### Step 3: Format Canonical NAP Block

Produce the NAP block in consistent format per references/nap-guidelines.md:

```
[Legal Business Name]
[Street Address], [Suite/Unit]
[City], [State Abbreviation] [ZIP]
([Area Code]) [XXX]-[XXXX]
[Website URL]
```

### Step 4: Generate Per-Platform Claim Sheets

For each missing platform from the audit, produce a claim sheet:

**[Platform Name]**
- Signup URL: [URL]
- Recommended description variant: [which one]
- Category suggestions: [2-3 platform-specific categories]
- Required fields: [list]
- Image requirements: [dimensions and format]
- Tips: [platform-specific advice]

### Step 5: Present Content Package

Deliver all content in a single organized output:
1. Description variants (copy-pasteable)
2. NAP block
3. Platform claim sheets (sorted by weight/priority)

Offer to generate specific image size guides or social media bio variations.
