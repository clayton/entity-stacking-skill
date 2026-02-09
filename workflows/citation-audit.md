# Workflow: Local Citation & NAP Consistency Audit

Focused audit of local business citations with NAP consistency checking.

## When to Use

When a local business wants to audit their citation presence and check for NAP (Name, Address, Phone) inconsistencies across directories. Estimated time: 10-15 minutes.

## Steps

### Step 1: Gather NAP Information

Ask user for canonical (correct) NAP:
- Legal business name
- Street address (USPS-formatted)
- Phone number (with area code)
- Website URL
- City, State, ZIP

### Step 2: Extract Brand Information

```bash
bash ~/.claude/skills/entity-stacking/scripts/extract-brand.sh --url "[URL]"
```

Compare extracted NAP with user-provided NAP. Flag any differences on the website itself.

### Step 3: Check All Citation Platforms

```bash
bash ~/.claude/skills/entity-stacking/scripts/check-platform.sh \
  --brand "[BRAND]" --domain "[DOMAIN]" \
  --category citations --business-type local --city "[CITY]"
```

### Step 4: Verify NAP on Found Listings

For each platform where status is "found", fetch the listing page and check:
- Is the business name exact? (watch for abbreviations, old names)
- Is the address format consistent? (Suite vs Ste, Street vs St)
- Is the phone number correct?
- Is the website URL correct?

### Step 5: Present Citation Report

**Canonical NAP:**

| Field | Value |
|---|---|
| Name | [LEGAL NAME] |
| Address | [FORMATTED ADDRESS] |
| Phone | [PHONE] |
| Website | [URL] |

**Citation Status:**

| Platform | Status | NAP Match | Issues |
|---|---|---|---|
| Yelp | Found/Missing | Yes/Partial/No | [specific issue] |
| BBB | ... | ... | ... |
| ... | ... | ... | ... |

**Summary:**
- Citations found: X/14
- NAP consistent: X/Y found
- NAP inconsistencies: [list specific issues]

**Priority Fixes:**
1. [Platform] -- [Issue to fix] -- [Update URL]
2. ...

**Missing Citations to Claim:**
1. [Platform] -- [Weight]pts -- [Claim URL]
2. ...
