# NAP Consistency Guidelines

NAP (Name, Address, Phone) consistency is the foundation of local entity signals.
Google cross-references business information across dozens of sources. When the same
NAP appears identically on every platform, it strengthens the entity signal. When it
varies, Google's confidence drops and the entity becomes ambiguous.

---

## Why Consistency Matters

- Google's Knowledge Graph reconciles brand data from multiple sources
- Inconsistent NAP creates duplicate or fragmented entity records
- Even minor formatting differences (St vs Street) can split signals
- Consistent NAP is worth a 5-point bonus in the entity stacking score
- Citation audits by Moz and BrightLocal consistently show NAP consistency correlates with local pack rankings

---

## Canonical Format

Choose ONE canonical format for each field and use it everywhere. Document it and
never deviate. Every profile, directory listing, press release, and schema markup
should use the exact same strings.

### Business Name

| Scenario | Use |
|---|---|
| Single legal name, no DBA | Legal name exactly as registered |
| DBA that matches the brand | DBA name (it's what customers search for) |
| Legal name differs from brand | Brand name everywhere public-facing; legal name only on legal/financial platforms |
| Franchise location | `Brand Name - City` or `Brand Name City Location` per franchisor guidelines |

Rules:
- Never abbreviate unless the abbreviation IS the brand (e.g., "IBM" not "International Business Machines")
- Never add keywords to the name (e.g., "Acme Plumbing - Best Austin Plumber")
- Never add location modifiers unless officially part of the name
- Use the same capitalization everywhere

### Address

Follow USPS Publication 28 formatting standards. USPS standardization is what
most data aggregators normalize to, so matching it reduces discrepancies.

**Street address:**

| USPS Standard | Example |
|---|---|
| Abbreviate directionals | `N`, `S`, `E`, `W`, `NE`, `SW` |
| Abbreviate suffix | `St`, `Ave`, `Blvd`, `Dr`, `Ln`, `Ct`, `Rd`, `Pl`, `Cir` |
| No periods after abbreviations | `St` not `St.`, `Ave` not `Ave.` |
| Apartment/Suite on same line | `123 N Main St Ste 200` |
| Use `Ste` for Suite | `Ste` not `Suite`, `#`, or `Ste.` |
| Use `Apt` for Apartment | `Apt` not `Apartment` or `#` |
| All caps (USPS preference) | Optional for digital; consistency matters more than case |

**City, State, ZIP:**

| Rule | Example |
|---|---|
| Full city name | `San Francisco` not `SF` or `S.F.` |
| Two-letter state abbreviation | `CA` not `Calif.` or `California` |
| ZIP+4 when available | `94105-1234` |
| No comma between state and ZIP | `San Francisco, CA 94105` |

**Canonical address example:**
```
123 N Main St Ste 200
Austin, TX 78701
```

### Phone Number

| Rule | Format |
|---|---|
| Standard format | `(512) 555-1234` |
| No country code for domestic | Drop `+1` -- most directories don't use it |
| Consistent separator | Parentheses for area code, hyphen between groups |
| Never use dots | `(512) 555-1234` not `512.555.1234` |
| Never use spaces only | `(512) 555-1234` not `512 555 1234` |
| Main line only | Use the primary business phone, not a tracking number |

**Call tracking numbers:** Never use a call tracking number as your NAP phone.
Tracking numbers create inconsistencies across platforms. If you must use call
tracking, use it only on your own website and keep the canonical number on all
third-party profiles.

---

## Common Inconsistencies to Watch For

### Name Variations
- `Acme Widgets LLC` vs `Acme Widgets` vs `Acme Widgets, LLC`
- `The Acme Company` vs `Acme Company`
- `Acme & Associates` vs `Acme and Associates`
- Old brand name still listed after a rebrand

### Address Variations
- `Street` vs `St` vs `St.`
- `Suite` vs `Ste` vs `Ste.` vs `#`
- `North` vs `N` vs `N.`
- `Building` vs `Bldg` vs `Bldg.`
- `Floor` vs `Fl` vs omitted entirely
- Old address still listed after a move
- P.O. Box listed on some platforms, physical address on others
- Missing or extra suite/unit number

### Phone Variations
- `(512) 555-1234` vs `512-555-1234` vs `512.555.1234`
- Tracking number on some platforms, main line on others
- Toll-free number on some, local on others
- Old phone number still listed

---

## Multiple Locations

Each location needs its own completely independent NAP record.

- Each location gets its own Google Business Profile
- Each location gets its own set of citations
- Never share a phone number across locations (each needs a unique main line)
- Use a consistent naming convention: `Brand Name - City` or `Brand Name (Neighborhood)`
- Each location should have a dedicated landing page on the website
- Track NAP for each location separately in audit spreadsheets

---

## Handling Rebrands and Moves

When the business name, address, or phone changes, update platforms in priority order
to minimize the period of inconsistency.

**Update priority (highest-weight platforms first):**

1. Google Business Profile
2. Website (header, footer, contact page, schema markup)
3. Facebook, LinkedIn, X
4. Yelp, BBB
5. Apple Maps, Bing Places
6. Remaining citation directories
7. Press release boilerplate
8. Industry-specific directories

**Tracking a transition:**

- Create a checklist of every platform from `platform-registry.md`
- Mark each as updated with the date
- Re-audit 30 days after completion to catch any reverted or missed listings
- For address changes: some platforms (Yelp, BBB) may require proof of new address
- For name changes: update the website first, then submit Google Business Profile name change, then cascade outward
- Keep a record of old NAP values so you can search for and find stale listings
