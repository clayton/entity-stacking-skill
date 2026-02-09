#!/usr/bin/env bash
# score-signals.sh -- Score entity signal check results and produce a graded report
# Input: JSON array of check results from check-platform.sh (file or stdin)
# Output: Scored JSON with grades, category breakdowns, and prioritized actions
source "$(dirname "$0")/api.sh"

RESULTS_FILE=""
BUSINESS_TYPE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --results-file) RESULTS_FILE="$2"; shift 2 ;;
    --business-type) BUSINESS_TYPE="$2"; shift 2 ;;
    *) shift ;;
  esac
done

# ── Read input from file or stdin ────────────────────────────────────────────

if [[ -n "$RESULTS_FILE" ]]; then
  if [[ ! -f "$RESULTS_FILE" ]]; then
    die_json "Results file not found: $RESULTS_FILE"
  fi
  INPUT=$(cat "$RESULTS_FILE")
elif [[ ! -t 0 ]]; then
  INPUT=$(cat)
else
  die_json "No input provided. Use --results-file <path> or pipe JSON via stdin."
fi

# Validate input is a JSON array
if ! echo "$INPUT" | jq -e 'type == "array"' >/dev/null 2>&1; then
  die_json "Input must be a JSON array of check results."
fi

# ── Score via jq ─────────────────────────────────────────────────────────────

JQ_FILTER=$(cat <<'JQEOF'
def weights:
{
  "citations": {
    "max": 25,
    "platforms": {
      "yelp": 4, "bbb": 3, "foursquare": 2, "yellow_pages": 2, "mapquest": 2,
      "hotfrog": 1, "brownbook": 1, "manta": 1, "citysearch": 1, "superpages": 1,
      "dexknows": 1, "merchant_circle": 1, "elocal": 1, "chamber_of_commerce": 1
    }
  },
  "social": {
    "max": 25,
    "platforms": {
      "linkedin": 5, "facebook": 4, "twitter": 4, "instagram": 3,
      "youtube": 3, "tiktok": 2, "pinterest": 2, "github": 2
    }
  },
  "reference": {
    "max": 25,
    "platforms": {
      "wikipedia": 5, "crunchbase": 4, "g2": 3, "capterra": 3, "producthunt": 3,
      "glassdoor": 2, "wellfound": 2, "pitchbook": 1, "trustpilot": 2
    }
  },
  "press": {
    "max": 15,
    "platforms": {
      "prnewswire": 4, "businesswire": 4, "globenewswire": 4, "yahoo_finance": 3
    }
  },
  "pr": {
    "max": 10,
    "platforms": {
      "podcasts": 3, "reviews": 3, "interviews": 2, "conferences": 2
    }
  }
};

def action_hint:
{
  "yelp": "Claim listing at https://biz.yelp.com",
  "bbb": "Apply for accreditation at https://www.bbb.org",
  "foursquare": "Add venue at https://foursquare.com/add-place",
  "yellow_pages": "Add listing at https://www.yellowpages.com",
  "mapquest": "Add business at https://www.mapquest.com",
  "hotfrog": "Add business at https://www.hotfrog.com",
  "brownbook": "Add listing at https://www.brownbook.net",
  "manta": "Claim listing at https://www.manta.com",
  "citysearch": "Add listing at https://www.citysearch.com",
  "superpages": "Add listing at https://www.superpages.com",
  "dexknows": "Add listing at https://www.dexknows.com",
  "merchant_circle": "Add business at https://www.merchantcircle.com",
  "elocal": "Add listing at https://www.elocal.com",
  "chamber_of_commerce": "Register at https://www.chamberofcommerce.com",
  "linkedin": "Claim company page at https://www.linkedin.com/company/setup/new",
  "facebook": "Create business page at https://www.facebook.com/pages/create",
  "twitter": "Create profile at https://twitter.com/i/flow/signup",
  "instagram": "Create business account at https://www.instagram.com",
  "youtube": "Create channel at https://www.youtube.com/create_channel",
  "tiktok": "Create business account at https://www.tiktok.com/business",
  "pinterest": "Create business account at https://www.pinterest.com/business/create",
  "github": "Create organization at https://github.com/organizations/plan",
  "wikipedia": "Create article at https://en.wikipedia.org (requires notability)",
  "crunchbase": "Add organization at https://www.crunchbase.com/add-new (free account required)",
  "g2": "Claim profile at https://www.g2.com",
  "capterra": "Add product at https://www.capterra.com",
  "producthunt": "Launch product at https://www.producthunt.com",
  "glassdoor": "Claim profile at https://www.glassdoor.com/employers",
  "wellfound": "Create profile at https://www.wellfound.com",
  "pitchbook": "Submit company at https://pitchbook.com",
  "trustpilot": "Claim profile at https://www.trustpilot.com/business",
  "prnewswire": "Distribute release at https://www.prnewswire.com",
  "businesswire": "Distribute release at https://www.businesswire.com",
  "globenewswire": "Distribute release at https://www.globenewswire.com",
  "yahoo_finance": "Distribute via PR wire for Yahoo Finance pickup",
  "podcasts": "Pitch guest appearances to relevant podcasts",
  "reviews": "Encourage customers to write reviews",
  "interviews": "Pitch founder interviews to media outlets",
  "conferences": "Apply to speak at industry conferences"
};

# Build found set from input
( [.[] | select(.status == "found") | .platform] ) as $found_platforms |
( [.[] | .platform] ) as $all_checked |

# NAP consistency
( [.[] | select(.status == "found" and .nap_consistent != null)] ) as $nap_entries |
( [$nap_entries[] | select(.nap_consistent == true)] | length ) as $nap_true |
( $nap_entries | length ) as $nap_total |
(
  if $nap_total == 0 then 0
  elif $nap_true == $nap_total then 5
  elif ($nap_true / $nap_total) > 0.8 then 3
  else 0
  end
) as $nap_bonus |

# Score each category
weights as $w |
action_hint as $hints |
(
  reduce ($w | keys[]) as $cat (
    {};
    . as $acc |
    $w[$cat].platforms as $plats |
    $w[$cat].max as $cat_max |
    ( [($plats | keys[]) as $p | select($found_platforms | index($p) != null) | $p] ) as $found |
    ( [($plats | keys[]) as $p | select($found_platforms | index($p) == null) | $p] ) as $missing |
    ( reduce $found[] as $p (0; . + $plats[$p]) ) as $earned |
    $acc + { ($cat): {
      "earned": $earned,
      "possible": $cat_max,
      "found": ($found | sort),
      "missing": ($missing | sort)
    }}
  )
) as $categories |

# Apply business type adjustments
$ENV.BUSINESS_TYPE as $btype |
(
  reduce ($categories | keys[]) as $cat (
    {};
    . as $acc |
    $categories[$cat] as $c |
    $w[$cat].max as $cat_max |
    (
      if $btype == "local" and $cat == "citations" then
        [($c.earned * 1.3), $cat_max] | min
      elif $btype == "local" and $cat == "reference" then
        ($c.earned * 0.7)
      elif $btype == "saas" and $cat == "citations" then
        ($c.earned * 0.7)
      elif $btype == "saas" and $cat == "reference" then
        [($c.earned * 1.3), $cat_max] | min
      else
        $c.earned
      end
    ) as $adjusted |
    $acc + { ($cat): ($c + { "adjusted": ($adjusted * 10 | round / 10) }) }
  )
) as $adjusted_categories |

# Total score
( reduce ($adjusted_categories | keys[]) as $cat (0; . + $adjusted_categories[$cat].adjusted) ) as $subtotal |
( ($subtotal + $nap_bonus) | round ) as $total |

# Grade
(
  if $total >= 80 then "A"
  elif $total >= 60 then "B"
  elif $total >= 40 then "C"
  elif $total >= 20 then "D"
  else "F"
  end
) as $grade |

# Prioritized actions: missing platforms sorted by weight desc
(
  [
    ($w | keys[]) as $cat |
    ($w[$cat].platforms | keys[]) as $p |
    select($found_platforms | index($p) == null) |
    {
      "platform": $p,
      "category": $cat,
      "weight": $w[$cat].platforms[$p],
      "action": ($hints[$p] // "Set up presence on \($p)")
    }
  ] | sort_by(-.weight)
) as $actions |

{
  "total_score": $total,
  "max_possible": 100,
  "grade": $grade,
  "nap_bonus": $nap_bonus,
  "business_type": (if $btype == "" or $btype == null then "hybrid" else $btype end),
  "categories": $adjusted_categories,
  "prioritized_actions": $actions
}
JQEOF
)

echo "$INPUT" | BUSINESS_TYPE="$BUSINESS_TYPE" jq "$JQ_FILTER"
