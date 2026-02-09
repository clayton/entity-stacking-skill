#!/usr/bin/env bash
# build-search-query.sh -- Build Google search URLs with operators
# Supports direct --query mode and --brand/--platform auto-construction
source "$(dirname "$0")/api.sh"

QUERY=""
OPERATOR=""
EXCLUDE_SITE=""
NUM_RESULTS=20
BRAND=""
PLATFORM=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --query)        QUERY="$2";        shift 2 ;;
    --operator)     OPERATOR="$2";     shift 2 ;;
    --exclude-site) EXCLUDE_SITE="$2"; shift 2 ;;
    --num-results)  NUM_RESULTS="$2";  shift 2 ;;
    --brand)        BRAND="$2";        shift 2 ;;
    --platform)     PLATFORM="$2";     shift 2 ;;
    *) shift ;;
  esac
done

# ── Platform-to-domain mapping ───────────────────────────────────────────────

platform_to_query() {
  local platform="${1:?}"
  local brand="${2:?}"

  case "$platform" in
    yelp)            echo "site:yelp.com \"${brand}\"" ;;
    bbb)             echo "site:bbb.org \"${brand}\"" ;;
    prnewswire)      echo "site:prnewswire.com \"${brand}\"" ;;
    businesswire)    echo "site:businesswire.com \"${brand}\"" ;;
    globenewswire)   echo "site:globenewswire.com \"${brand}\"" ;;
    yahoo-finance)   echo "site:finance.yahoo.com \"${brand}\"" ;;
    foursquare)      echo "site:foursquare.com \"${brand}\"" ;;
    tiktok)          echo "site:tiktok.com \"${brand}\"" ;;
    pinterest)       echo "site:pinterest.com \"${brand}\"" ;;
    pitchbook)       echo "site:pitchbook.com \"${brand}\"" ;;
    capterra)        echo "site:capterra.com \"${brand}\"" ;;
    glassdoor)       echo "site:glassdoor.com \"${brand}\"" ;;
    podcast)         echo "\"${brand}\" (podcast OR interview OR episode)" ;;
    review)          echo "\"${brand}\" review" ;;
    interview)       echo "\"${brand}\" (interview OR \"spoke with\" OR \"talked to\")" ;;
    conference)      echo "\"${brand}\" (conference OR summit OR speaker OR keynote)" ;;
    *)               die_json "Unknown platform: ${platform}" ;;
  esac
}

# ── Build the query ──────────────────────────────────────────────────────────

full_query=""

if [[ -n "$QUERY" ]]; then
  # Direct query mode (same as link-builder)
  if [[ -n "$OPERATOR" ]]; then
    full_query="${OPERATOR}${QUERY}"
  else
    full_query="$QUERY"
  fi
elif [[ -n "$BRAND" && -n "$PLATFORM" ]]; then
  # Auto-construct from brand + platform
  full_query="$(platform_to_query "$PLATFORM" "$BRAND")"

  # For review platform, append -site: exclusion if provided
  if [[ "$PLATFORM" == "review" && -n "$EXCLUDE_SITE" ]]; then
    full_query="${full_query} -site:${EXCLUDE_SITE}"
    EXCLUDE_SITE=""  # Already applied
  fi
else
  die_json "Missing required arguments. Provide --query or both --brand and --platform."
fi

# Apply --exclude-site if not already consumed
if [[ -n "$EXCLUDE_SITE" ]]; then
  full_query="${full_query} -site:${EXCLUDE_SITE}"
fi

# ── Build URL and output JSON ────────────────────────────────────────────────

encoded_query=$(url_encode "$full_query")
search_url="https://www.google.com/search?q=${encoded_query}&num=${NUM_RESULTS}"

jq -n \
  --arg query "$full_query" \
  --arg url "$search_url" \
  '{
    query: $query,
    search_url: $url,
    instructions: "Navigate to search_url using Playwright (browser_navigate). Then use browser_snapshot to read the search results."
  }'
