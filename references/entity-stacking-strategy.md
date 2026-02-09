# Entity Stacking Strategy

Entity stacking is the practice of building a consistent, verifiable brand presence
across multiple authoritative platforms so that Google recognizes the brand as a
real-world entity. The more corroborating signals Google finds, the stronger its
confidence in the entity -- improving Knowledge Graph inclusion, brand SERP
appearance, and E-E-A-T evaluation.

---

## How Google Uses Entity Signals

### Knowledge Graph

Google's Knowledge Graph is a database of real-world entities (people, places,
organizations, products). Entities in the Knowledge Graph get:
- Knowledge panels on brand searches
- Entity-based disambiguation in search results
- Structured data that feeds into AI overviews and featured snippets

Google populates the Knowledge Graph by reconciling data from dozens of sources.
If multiple independent, authoritative sources agree that "Acme Corp" is a software
company at 123 Main St in Austin, TX, Google gains confidence and creates or
enriches the entity record.

### E-E-A-T

Experience, Expertise, Authoritativeness, and Trustworthiness signals are partly
derived from entity recognition. A brand that Google recognizes as an entity
inherently carries more authority than an unknown domain. Entity signals feed into:
- Site-level authority assessments
- Author entity recognition (for content creators)
- Publisher trustworthiness for news and YMYL content

### Brand SERP

A brand's search results page is a direct reflection of its entity strength. Strong
entity signals produce:
- Knowledge panel (right rail)
- Social profile sitelinks
- Rich results from structured data
- News carousel from press coverage
- "People also ask" entries about the brand

### Entity Disambiguation

When multiple entities share a name, Google uses corroborating signals to determine
which one the searcher means. Strong entity stacking ensures Google serves YOUR
brand, not a competitor with a similar name.

---

## The Signal Threshold

Google does not formally publish a threshold, but SEO research and testing
consistently show that brands need approximately 30-50 corroborating signals across
different platforms and source types before Google begins treating them as a
recognized entity. Below this threshold, the brand may appear in search results but
lacks Knowledge Graph features and entity-level authority.

**What counts as a signal:**
- A consistent NAP listing on an authoritative directory
- An active social profile with matching brand information
- A mention on a reference/authority site (Wikipedia, Crunchbase, G2)
- A press release distributed through a recognized wire service
- Earned media mentions (podcasts, reviews, interviews, conference talks)
- Structured data (schema.org) on the brand's own website

**What does not count (or counts weakly):**
- Listings on low-authority or spammy directories
- Profiles with no content or activity
- Mentions without a brand name match (generic references)
- Duplicate listings on the same platform
- Self-published content without external corroboration

---

## Priority Order for Building Signals

Build signals from the foundation up. Each layer reinforces the layers below it.

### Layer 1: Foundation

**Google Business Profile** (for local/hybrid) or **Google Merchant Center** (for e-commerce)

This is the single most important signal. Google trusts its own platform first.
Complete every field: business name, address, phone, hours, categories, description,
photos, and attributes.

### Layer 2: Core Social Profiles

LinkedIn, Facebook, X/Twitter, Instagram, YouTube

These platforms have high domain authority and are heavily crawled. Google directly
displays social sitelinks in brand SERP. Ensure:
- Exact NAP match (where applicable)
- Consistent brand description
- Link to the canonical website
- Active posting (at least monthly)

### Layer 3: Citation Directories

Yelp, BBB, Foursquare, Yellow Pages, MapQuest, and the remaining citation platforms
in the platform registry.

These provide the high-volume corroboration that pushes past the signal threshold.
Focus on the highest-weight platforms first (Yelp at 4pts, BBB at 3pts).

### Layer 4: Reference Sites

Crunchbase, G2, Capterra, Product Hunt, Wellfound, Wikipedia

These carry outsized authority weight. A Wikipedia article alone can trigger a
Knowledge Panel. Crunchbase is a primary data source for Google's Knowledge Graph.
These are harder to get listed on but provide disproportionate signal value.

### Layer 5: Press Coverage

PRNewswire, BusinessWire, GlobeNewsWire

Distributing press releases through recognized wire services creates signals across
hundreds of news outlets simultaneously. A single wire distribution can generate
20+ indexed pages mentioning the brand with consistent information.

### Layer 6: PR Mentions and Thought Leadership

Podcast appearances, industry reviews, interviews, conference talks

These are earned signals that Google weighs heavily because they cannot be
manufactured at scale. They demonstrate real-world relevance and expertise.

---

## Industry-Specific Recommendations

### Local Businesses (restaurants, retail, services)

**Priority:** Citations > Social > Reviews > Reference

1. Google Business Profile (complete and verified)
2. Yelp, BBB, Foursquare, Yellow Pages (top citation platforms)
3. Facebook, Instagram (where customers look)
4. Remaining citation directories (volume)
5. Glassdoor, Trustpilot (reviews and employer brand)
6. Press releases for major milestones

**Key metric:** NAP consistency across all citations. Run a citation audit before
expanding to new platforms.

### SaaS Companies

**Priority:** Reference Sites > Social > Press > Citations

1. Google search presence (structured data on website)
2. Crunchbase, G2, Capterra, Product Hunt (authority references)
3. LinkedIn, X/Twitter, GitHub (industry social)
4. Press releases for funding, launches, milestones
5. Podcast appearances and thought leadership
6. Wikipedia (when notability criteria are met)

**Key metric:** Reference site completeness. G2 and Crunchbase profiles carry
more weight than citation directories for SaaS.

### E-Commerce

**Priority:** Social + Reviews > Citations > Reference > Press

1. Google Merchant Center (product feed)
2. Facebook, Instagram, Pinterest, TikTok (shopping-oriented social)
3. Trustpilot, BBB (trust and review signals)
4. Crunchbase, Product Hunt (if venture-backed or notable)
5. Press releases for product launches
6. YouTube (product demonstrations and reviews)

**Key metric:** Review volume and rating across platforms.

### Professional Services (law, accounting, consulting)

**Priority:** LinkedIn + Reference > Citations > Social > Press

1. LinkedIn (company page + individual profiles for principals)
2. Google Business Profile (for local presence)
3. Crunchbase, Wellfound (if applicable)
4. BBB, Chamber of Commerce, industry-specific directories
5. Glassdoor (employer brand)
6. Press releases, thought leadership, speaking engagements

**Key metric:** LinkedIn completeness and Glassdoor rating.

---

## Maintenance Cadence

Entity stacking is not a one-time project. Platforms change, information drifts,
and profiles go stale.

| Task | Frequency |
|---|---|
| Full entity stacking audit | Quarterly |
| NAP consistency check | After any name, address, or phone change |
| Social profile review | Monthly (check for broken links, outdated info) |
| Duplicate listing scan | Quarterly |
| New platform evaluation | Semi-annually |
| Press release distribution | On major milestones (funding, launches, awards) |
| Review response | Weekly |
| Schema markup validation | After any website redesign or CMS update |

---

## Schema.org Markup

Structured data on the brand's own website provides a direct signal to Google about
entity information. It does not replace external signals but reinforces them.

### Key Schema Types

**Organization** (for all businesses):
```json
{
  "@context": "https://schema.org",
  "@type": "Organization",
  "name": "Acme Corp",
  "url": "https://acme.com",
  "logo": "https://acme.com/logo.png",
  "sameAs": [
    "https://linkedin.com/company/acme-corp",
    "https://x.com/acmecorp",
    "https://facebook.com/acmecorp"
  ],
  "contactPoint": {
    "@type": "ContactPoint",
    "telephone": "(512) 555-1234",
    "contactType": "customer service"
  }
}
```

**LocalBusiness** (for local/hybrid businesses):
Extends Organization with address, geo coordinates, hours, and service area.

**SoftwareApplication** (for SaaS products):
Adds applicationCategory, operatingSystem, offers, and aggregateRating.

### sameAs Property

The `sameAs` array is critical for entity stacking. It tells Google which external
profiles belong to this entity. Include every verified social profile, reference
site listing, and authoritative directory profile.

---

## Common Mistakes

| Mistake | Why It Hurts | Fix |
|---|---|---|
| Inconsistent NAP across platforms | Fragments entity signals | Audit and standardize using `nap-guidelines.md` |
| Abandoned profiles with no activity | Signals a dead or unreliable brand | Post at least monthly or remove the profile |
| Fake or purchased reviews | Google penalizes and may delist | Focus on earning genuine reviews |
| Duplicate listings on the same platform | Confuses Google's entity reconciliation | Merge or remove duplicates |
| Missing schema.org markup | Missed opportunity for direct signaling | Add Organization (or LocalBusiness) schema |
| Keyword-stuffed business names | Violates Google guidelines, risks suspension | Use the real business name only |
| Ignoring negative reviews | Hurts trust signals and engagement metrics | Respond professionally to all reviews |
| Only building citations, ignoring other categories | Unbalanced signal profile | Build across all 5 categories |
| No press releases | Missing high-authority distributed signals | Distribute at least 1-2 per year for milestones |
| Not linking profiles back to website | Weakens the connection between signals | Add website URL to every profile |
