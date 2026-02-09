# Platform Registry

Master database of all platforms used for entity signal scoring. Each platform contributes
weighted points toward a total possible score of 100 (plus a 5-point NAP consistency bonus).

## Overview

### Check Methods

| Method | Description | How It Works |
|---|---|---|
| `direct_url` | Construct a URL from the brand slug and check for a valid page | Build URL from pattern, HTTP GET, check for 200 status and brand-name match in body |
| `site_search` | Search a platform's own search feature for the brand | Build search URL from pattern, fetch results page, look for brand match in results HTML |
| `browser_search` | Search Google (or similar) with site/keyword operators | Build a Google search query, fetch results, look for matching result links |

### Weight System

Points are distributed across five categories that sum to 100:

| Category | Max Points | What It Measures |
|---|---|---|
| Citations | 25 | Directory listings and local citation consistency |
| Social | 25 | Social media profile presence and completeness |
| Reference | 25 | Authority/reference site mentions and profiles |
| Press | 15 | Press release distribution and news coverage |
| PR/Mentions | 10 | Earned media: podcasts, reviews, interviews, conferences |

### Business Type Filtering

Each platform is tagged with the business types it applies to:

- **local** -- brick-and-mortar businesses with a physical address
- **saas** -- software/online-only businesses
- **hybrid** -- businesses that have both physical and online presence
- **all** -- applies to every business type

When scoring, platforms whose type does not match the target business are skipped.

### URL Pattern Variables

| Variable | Description | Example |
|---|---|---|
| `{slug}` | Slugified brand name (lowercase, hyphens) | `acme-widgets` |
| `{brand}` | URL-encoded brand name | `Acme%20Widgets` |
| `{domain}` | Bare domain without protocol | `acmewidgets.com` |
| `{Name}` | Wikipedia-style name (first letter caps, spaces) | `Acme_Widgets` |

---

## Citations (25 pts)

| Platform | Business Types | Check Method | URL Pattern | Claim/Signup URL | Weight | Required Fields | Max Desc Length | Image Requirements |
|---|---|---|---|---|---|---|---|---|
| Yelp | local, hybrid | direct_url | `yelp.com/biz/{slug}` | biz.yelp.com | 4 | NAP, hours, categories | 5000 chars | Logo, 3+ photos |
| BBB | local, hybrid | site_search | `bbb.org/search?find_text={brand}` | bbb.org/get-accredited | 3 | NAP, legal name | 1000 chars | Logo |
| Foursquare | local, hybrid | browser_search | `foursquare.com/v/{slug}` | business.foursquare.com | 2 | NAP, categories | 300 chars | Logo, photos |
| Yellow Pages | local, hybrid | site_search | `yellowpages.com/search?search_terms={brand}` | yellowpages.com/claim | 2 | NAP, categories | 4000 chars | Logo |
| MapQuest | local, hybrid | site_search | `mapquest.com/search/{brand}` | mapquest.com/claim | 2 | NAP | 500 chars | Logo |
| HotFrog | local, hybrid | site_search | `hotfrog.com/search/{brand}` | hotfrog.com/add-business | 1 | NAP, categories | 2000 chars | Logo, photos |
| BrownBook | local, hybrid | site_search | `brownbook.net/search/{brand}` | brownbook.net/add-business | 1 | NAP | 500 chars | Logo |
| Manta | local, hybrid | direct_url | `manta.com/c/{slug}` | manta.com/claim | 1 | NAP, revenue range | 1000 chars | Logo |
| CitySearch | local, hybrid | site_search | `citysearch.com/search?what={brand}` | citysearch.com | 1 | NAP | 500 chars | Logo |
| Superpages | local, hybrid | site_search | `superpages.com/search?q={brand}` | superpages.com/claim | 1 | NAP | 1000 chars | Logo |
| DexKnows | local, hybrid | site_search | `dexknows.com/search?q={brand}` | dexknows.com | 1 | NAP | 500 chars | Logo |
| Merchant Circle | local, hybrid | site_search | `merchantcircle.com/search?q={brand}` | merchantcircle.com/signup | 1 | NAP | 2000 chars | Logo |
| eLocal | local, hybrid | site_search | `elocal.com/search?q={brand}` | elocal.com | 1 | NAP | 500 chars | Logo |
| Chamber of Commerce | local, hybrid | site_search | `chamberofcommerce.com/search?q={brand}` | chamberofcommerce.com/add | 1 | NAP, industry | 1000 chars | Logo |

**Category total: 25 pts** (14 platforms)

---

## Social (25 pts)

| Platform | Business Types | Check Method | URL Pattern | Claim/Signup URL | Weight | Required Fields | Max Desc Length | Image Requirements |
|---|---|---|---|---|---|---|---|---|
| LinkedIn | all | direct_url | `linkedin.com/company/{slug}` | linkedin.com/company/setup/new | 5 | Company name, industry, size | 2000 chars | Logo (300x300), banner (1128x191) |
| Facebook | all | direct_url | `facebook.com/{slug}` | facebook.com/pages/create | 4 | NAP, categories, hours | 255 chars | Logo (180x180), cover (820x312) |
| X/Twitter | all | direct_url | `x.com/{slug}` | x.com/i/flow/signup | 4 | Bio, URL, location | 160 chars | Profile (400x400), header (1500x500) |
| Instagram | all | direct_url | `instagram.com/{slug}` | instagram.com | 3 | Bio, URL | 150 chars | Profile (320x320) |
| YouTube | all | direct_url | `youtube.com/@{slug}` | youtube.com/channel_switcher | 3 | Channel description, URL | 1000 chars | Profile (800x800), banner (2560x1440) |
| TikTok | all | browser_search | `tiktok.com/@{slug}` | tiktok.com/signup | 2 | Bio, URL | 80 chars | Profile (200x200) |
| Pinterest | all | browser_search | `pinterest.com/{slug}` | pinterest.com/business/create | 2 | About, URL | 500 chars | Profile (165x165) |
| GitHub | saas, hybrid | direct_url | `github.com/{slug}` | github.com/organizations/plan | 2 | Bio, URL, location | 160 chars | Avatar (500x500) |

**Category total: 25 pts** (8 platforms)

---

## Reference (25 pts)

| Platform | Business Types | Check Method | URL Pattern | Claim/Signup URL | Weight | Required Fields | Max Desc Length | Image Requirements |
|---|---|---|---|---|---|---|---|---|
| Wikipedia | all | direct_url | `en.wikipedia.org/wiki/{Name}` | en.wikipedia.org/wiki/Special:CreateAccount | 5 | Notability sources | N/A (encyclopedic) | N/A |
| Crunchbase | saas, hybrid | direct_url | `crunchbase.com/organization/{slug}` | crunchbase.com/add-new | 4 | Company info, funding | 500 chars | Logo (200x200) |
| G2 | saas, hybrid | direct_url | `g2.com/products/{slug}/reviews` | sell.g2.com | 3 | Product info, categories | 1000 chars | Logo, screenshots |
| Capterra | saas, hybrid | site_search | `capterra.com/search?q={brand}` | capterra.com/vendors/sign-up | 3 | Product info, pricing | 750 chars | Logo, screenshots |
| Product Hunt | saas, hybrid | direct_url | `producthunt.com/products/{slug}` | producthunt.com/posts/new | 3 | Tagline, description | 260 chars (tagline), 600 (desc) | Logo (240x240), gallery |
| Glassdoor | all | site_search | `glassdoor.com/Search/results.htm?keyword={brand}` | glassdoor.com/employers | 2 | Company info, culture | 2000 chars | Logo, office photos |
| Wellfound | saas, hybrid | direct_url | `wellfound.com/company/{slug}` | wellfound.com/recruit/sign-up | 2 | Company info, jobs | 500 chars | Logo (400x400) |
| PitchBook | saas, hybrid | browser_search | `pitchbook.com/profiles/company/{slug}` | pitchbook.com | 1 | Company financials | N/A | Logo |
| Trustpilot | all | direct_url | `trustpilot.com/review/{domain}` | business.trustpilot.com | 2 | Company info | 500 chars | Logo |

**Category total: 25 pts** (9 platforms)

---

## Press (15 pts)

| Platform | Business Types | Check Method | URL Pattern | Claim/Signup URL | Weight | Required Fields | Max Desc Length | Image Requirements |
|---|---|---|---|---|---|---|---|---|
| PRNewswire | all | browser_search | Google: `site:prnewswire.com "{brand}"` | prnewswire.com/account/online-membership-application | 4 | Press release | 600 words | Logo, multimedia |
| BusinessWire | all | browser_search | Google: `site:businesswire.com "{brand}"` | businesswire.com/portal/site/home | 4 | Press release | 600 words | Logo, multimedia |
| GlobeNewsWire | all | browser_search | Google: `site:globenewswire.com "{brand}"` | globenewswire.com | 4 | Press release | 600 words | Logo |
| Yahoo Finance | all | browser_search | Google: `site:finance.yahoo.com "{brand}"` | N/A (earned via press distribution) | 3 | N/A | N/A | N/A |

**Category total: 15 pts** (4 platforms)

---

## PR/Mentions (10 pts)

| Platform | Business Types | Check Method | URL Pattern | Claim/Signup URL | Weight | Required Fields | Max Desc Length | Image Requirements |
|---|---|---|---|---|---|---|---|---|
| Podcast Appearances | all | browser_search | Google: `"{brand}" (podcast OR interview OR episode)` | N/A (outreach) | 3 | N/A | N/A | N/A |
| Industry Reviews | all | browser_search | Google: `"{brand}" review -site:{domain}` | N/A (outreach) | 3 | N/A | N/A | N/A |
| Interview Mentions | all | browser_search | Google: `"{brand}" (interview OR "spoke with" OR "talked to")` | N/A (outreach) | 2 | N/A | N/A | N/A |
| Conference Mentions | all | browser_search | Google: `"{brand}" (conference OR summit OR speaker OR keynote)` | N/A (outreach) | 2 | N/A | N/A | N/A |

**Category total: 10 pts** (4 platforms)

---

## Notes

- **Total possible points:** 100 (+ 5 NAP consistency bonus)
- **NAP bonus:** Awarded when Name, Address, and Phone are consistent across all found listings
- **Business type filtering:** Local businesses skip saas-only platforms (e.g., G2, Crunchbase) and SaaS businesses skip local-only platforms (e.g., Yelp, Yellow Pages). Hybrid businesses are checked against all platforms.
- **Platform count:** 39 platforms across 5 categories
- **Check methods summary:**
  - `direct_url` -- fastest; builds a deterministic URL and checks HTTP status + body match
  - `site_search` -- medium; uses the platform's own search page to find the brand
  - `browser_search` -- slowest; queries Google with site-specific or keyword operators
