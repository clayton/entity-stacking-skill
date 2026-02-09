#!/usr/bin/env bash
# check-platform.sh -- Check brand presence across third-party platforms
#
# Usage:
#   ./check-platform.sh --brand "Name" --domain "example.com" --platform "yelp"
#   ./check-platform.sh --brand "Name" --domain "example.com" --category "citations"
#
# Options:
#   --brand NAME            Brand name (required)
#   --domain DOMAIN         Brand domain (required)
#   --platform PLATFORM     Check a single platform
#   --category CATEGORY     Check all platforms in a category
#                           (citations|social|reference|press|pr)
#   --business-type TYPE    Filter by business type (local|saas|hybrid)
#   --city CITY             City for local searches (optional)
#
# Must provide either --platform or --category.
#
# Output:
#   JSON array to stdout with platform check results.
#   Diagnostics and progress info go to stderr.
#
# Dependencies:
#   - curl, jq (checked by api.sh)
#   - build-search-query.sh (for browser_search platforms)

source "$(dirname "$0")/api.sh"

# ── Argument Parsing ─────────────────────────────────────────────────────────

BRAND=""
DOMAIN=""
PLATFORM=""
CATEGORY=""
BUSINESS_TYPE=""
CITY=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brand)         BRAND="${2:?'--brand requires a value'}";         shift 2 ;;
    --domain)        DOMAIN="${2:?'--domain requires a value'}";       shift 2 ;;
    --platform)      PLATFORM="${2:?'--platform requires a value'}";   shift 2 ;;
    --category)      CATEGORY="${2:?'--category requires a value'}";   shift 2 ;;
    --business-type) BUSINESS_TYPE="${2:?'--business-type requires a value'}"; shift 2 ;;
    --city)          CITY="${2:?'--city requires a value'}";           shift 2 ;;
    --help|-h)
      sed -n '2,/^$/s/^# //p' "$0" >&2
      exit 0
      ;;
    *) shift ;;
  esac
done

# ── Input Validation ─────────────────────────────────────────────────────────

if [[ -z "$BRAND" ]]; then
  die_json "No brand specified. Use --brand \"Name\""
fi

if [[ -z "$DOMAIN" ]]; then
  die_json "No domain specified. Use --domain \"example.com\""
fi

if [[ -z "$PLATFORM" && -z "$CATEGORY" ]]; then
  die_json "Must provide either --platform or --category"
fi

if [[ -n "$CATEGORY" ]]; then
  case "$CATEGORY" in
    citations|social|reference|press|pr) ;;
    *) die_json "Invalid category: $CATEGORY. Must be citations|social|reference|press|pr" ;;
  esac
fi

SLUG="$(slugify "$BRAND")"
WIKI_NAME="$(echo "$BRAND" | sed 's/ /_/g')"
ENCODED_BRAND="$(url_encode_brand "$BRAND")"
SCRIPT_DIR="$(dirname "$0")"

echo "Checking platform presence for: $BRAND ($DOMAIN)" >&2
echo "  Slug: $SLUG | Wiki name: $WIKI_NAME" >&2

# ── Platform Definitions ─────────────────────────────────────────────────────
# Format: platform|check_method|url_template|types|category|weight
# url_template uses placeholders: {slug}, {Name}, {domain}, {brand}

PLATFORM_DEFS=(
  # DIRECT_URL - citations
  "yelp|direct_url|https://www.yelp.com/biz/{slug}|local,hybrid|citations|4"
  "manta|direct_url|https://www.manta.com/c/{slug}|local,hybrid|citations|1"
  # DIRECT_URL - social
  "linkedin|direct_url|https://www.linkedin.com/company/{slug}|all|social|5"
  "facebook|direct_url|https://www.facebook.com/{slug}|all|social|4"
  "twitter|direct_url|https://x.com/{slug}|all|social|4"
  "instagram|direct_url|https://www.instagram.com/{slug}|all|social|3"
  "youtube|direct_url|https://www.youtube.com/@{slug}|all|social|3"
  "github|direct_url|https://github.com/{slug}|saas,hybrid|social|2"
  # DIRECT_URL - reference
  "wikipedia|direct_url|https://en.wikipedia.org/wiki/{Name}|all|reference|5"
  "crunchbase|direct_url|https://www.crunchbase.com/organization/{slug}|saas,hybrid|reference|4"
  "g2|direct_url|https://www.g2.com/products/{slug}/reviews|saas,hybrid|reference|3"
  "producthunt|direct_url|https://www.producthunt.com/products/{slug}|saas,hybrid|reference|3"
  "wellfound|direct_url|https://wellfound.com/company/{slug}|saas,hybrid|reference|2"
  "trustpilot|direct_url|https://www.trustpilot.com/review/{domain}|all|reference|2"
  # SITE_SEARCH - citations
  "bbb|site_search|https://www.bbb.org/search?find_text={brand}&find_country=US&find_type=Category|local,hybrid|citations|3"
  "yellow_pages|site_search|https://www.yellowpages.com/search?search_terms={brand}|local,hybrid|citations|2"
  "mapquest|site_search|https://www.mapquest.com/search/{brand}|local,hybrid|citations|2"
  "hotfrog|site_search|https://www.hotfrog.com/search/us/{brand}|local,hybrid|citations|1"
  "brownbook|site_search|https://www.brownbook.net/businesses/?search={brand}|local,hybrid|citations|1"
  "citysearch|defunct||local,hybrid|citations|1"
  "superpages|site_search|https://www.superpages.com/search?q={brand}|local,hybrid|citations|1"
  "dexknows|defunct||local,hybrid|citations|1"
  "merchant_circle|site_search|https://www.merchantcircle.com/search?q={brand}|local,hybrid|citations|1"
  "elocal|defunct||local,hybrid|citations|1"
  "chamber|site_search|https://www.chamberofcommerce.com/search?q={brand}|local,hybrid|citations|1"
  # SITE_SEARCH - reference
  "capterra|site_search|https://www.capterra.com/search/?query={brand}|saas,hybrid|reference|3"
  "glassdoor|site_search|https://www.glassdoor.com/Search/results.htm?keyword={brand}|all|reference|2"
  # BROWSER_SEARCH - citations
  "foursquare|browser_search|site:foursquare.com \"{brand}\"|local,hybrid|citations|2"
  # BROWSER_SEARCH - social
  "tiktok|browser_search|site:tiktok.com \"@\" \"{brand}\"|all|social|2"
  "pinterest|browser_search|site:pinterest.com \"{brand}\"|all|social|2"
  # BROWSER_SEARCH - reference
  "pitchbook|browser_search|site:pitchbook.com \"{brand}\"|saas,hybrid|reference|1"
  # BROWSER_SEARCH - press
  "prnewswire|browser_search|site:prnewswire.com \"{brand}\"|all|press|4"
  "businesswire|browser_search|site:businesswire.com \"{brand}\"|all|press|4"
  "globenewswire|browser_search|site:globenewswire.com \"{brand}\"|all|press|4"
  "yahoo_finance|browser_search|site:finance.yahoo.com \"{brand}\"|all|press|3"
  # BROWSER_SEARCH - pr
  "podcasts|browser_search|\"{brand}\" (podcast OR interview OR episode)|all|pr|3"
  "reviews|browser_search|\"{brand}\" review -site:{domain}|all|pr|3"
  "interviews|browser_search|\"{brand}\" (interview OR \"spoke with\")|all|pr|2"
  "conferences|browser_search|\"{brand}\" (conference OR summit OR speaker)|all|pr|2"
)

# ── Helper: Check business type applicability ────────────────────────────────

is_type_applicable() {
  local platform_types="$1"
  local biz_type="$2"

  # No filter set = always applicable
  if [[ -z "$biz_type" ]]; then
    return 0
  fi

  # "all" means any business type
  if [[ "$platform_types" == "all" ]]; then
    return 0
  fi

  # Check if biz_type is in the comma-separated types list
  if echo ",$platform_types," | grep -q ",$biz_type,"; then
    return 0
  fi

  return 1
}

# ── Helper: Expand URL template ──────────────────────────────────────────────

expand_url_template() {
  local template="$1"
  template="${template//\{slug\}/$SLUG}"
  template="${template//\{Name\}/$WIKI_NAME}"
  template="${template//\{domain\}/$DOMAIN}"
  template="${template//\{brand\}/$ENCODED_BRAND}"
  echo "$template"
}

# ── Helper: Check a single platform ─────────────────────────────────────────

check_platform() {
  local name="$1"
  local method="$2"
  local url_template="$3"
  local types="$4"
  local cat="$5"
  local weight="$6"

  echo "Checking $name ($method)..." >&2

  # Business type filtering
  if ! is_type_applicable "$types" "$BUSINESS_TYPE"; then
    echo "  Skipping $name: not applicable for business type '$BUSINESS_TYPE'" >&2
    jq -n \
      --arg platform "$name" \
      --arg category "$cat" \
      --arg status "not_applicable" \
      --arg check_method "$method" \
      --argjson weight "$weight" \
      '{
        platform: $platform,
        category: $category,
        status: $status,
        url: null,
        check_method: $check_method,
        weight: $weight,
        nap_consistent: null
      }'
    return
  fi

  # Defunct platforms
  if [[ "$method" == "defunct" ]]; then
    echo "  $name is defunct, skipping." >&2
    jq -n \
      --arg platform "$name" \
      --arg category "$cat" \
      --arg check_method "defunct" \
      --argjson weight "$weight" \
      '{
        platform: $platform,
        category: $category,
        status: "not_applicable",
        url: null,
        check_method: $check_method,
        weight: $weight,
        nap_consistent: null
      }'
    return
  fi

  rate_limit_sleep

  case "$method" in
    direct_url)
      check_direct_url "$name" "$url_template" "$cat" "$weight"
      ;;
    site_search)
      check_site_search "$name" "$url_template" "$cat" "$weight"
      ;;
    browser_search)
      check_browser_search "$name" "$url_template" "$cat" "$weight"
      ;;
    *)
      echo "  Unknown method: $method" >&2
      jq -n \
        --arg platform "$name" \
        --arg category "$cat" \
        --arg check_method "$method" \
        --argjson weight "$weight" \
        '{
          platform: $platform,
          category: $category,
          status: "error",
          url: null,
          check_method: $check_method,
          weight: $weight,
          nap_consistent: null
        }'
      ;;
  esac
}

# ── Check: direct_url ───────────────────────────────────────────────────────

check_direct_url() {
  local name="$1"
  local url_template="$2"
  local cat="$3"
  local weight="$4"

  local url
  url="$(expand_url_template "$url_template")"

  echo "  URL: $url" >&2

  local http_status
  http_status="$(curl_head "$url")"
  echo "  HTTP status: $http_status" >&2

  local status="error"
  local final_url="$url"

  if [[ "$http_status" =~ ^[23][0-9][0-9]$ ]]; then
    # Got a 2xx or 3xx -- verify brand/domain appears in body to avoid false positives
    # curl_get follows redirects (-L), so 3xx will resolve
    echo "  Verifying brand presence in page body..." >&2
    local body_file
    body_file="$(mktemp)"
    curl_get "$url" > "$body_file" 2>/dev/null || true

    if grep -qiF "$BRAND" "$body_file" 2>/dev/null || grep -qiF "$DOMAIN" "$body_file" 2>/dev/null; then
      status="found"
      echo "  => FOUND (brand/domain confirmed in body)" >&2
    else
      status="possible_match"
      echo "  => POSSIBLE MATCH (page exists but brand/domain not in body)" >&2
    fi
    rm -f "$body_file"
  elif [[ "$http_status" == "404" ]]; then
    status="not_found"
    final_url=""
    echo "  => NOT FOUND (404)" >&2
  else
    status="error"
    final_url=""
    echo "  => ERROR (HTTP $http_status)" >&2
  fi

  jq -n \
    --arg platform "$name" \
    --arg category "$cat" \
    --arg status "$status" \
    --arg url "$final_url" \
    --arg check_method "direct_url" \
    --argjson weight "$weight" \
    '{
      platform: $platform,
      category: $category,
      status: $status,
      url: (if $url == "" then null else $url end),
      check_method: $check_method,
      weight: $weight,
      nap_consistent: null
    }'
}

# ── Check: site_search ──────────────────────────────────────────────────────

check_site_search() {
  local name="$1"
  local url_template="$2"
  local cat="$3"
  local weight="$4"

  local search_url
  search_url="$(expand_url_template "$url_template")"

  echo "  Search URL: $search_url" >&2

  local body_file
  body_file="$(mktemp)"
  curl_get "$search_url" > "$body_file" 2>/dev/null || true

  local status="not_found"

  if [[ ! -s "$body_file" ]]; then
    status="error"
    echo "  => ERROR (empty response)" >&2
  else
    if grep -qiF "$BRAND" "$body_file" 2>/dev/null || grep -qiF "$DOMAIN" "$body_file" 2>/dev/null; then
      status="found"
      echo "  => FOUND (brand/domain in search results)" >&2
    else
      status="not_found"
      echo "  => NOT FOUND (brand/domain not in search results)" >&2
    fi
  fi

  rm -f "$body_file"

  jq -n \
    --arg platform "$name" \
    --arg category "$cat" \
    --arg status "$status" \
    --arg search_url "$search_url" \
    --arg check_method "site_search" \
    --argjson weight "$weight" \
    '{
      platform: $platform,
      category: $category,
      status: $status,
      url: (if $status == "found" then $search_url else null end),
      check_method: $check_method,
      weight: $weight,
      nap_consistent: null
    }'
}

# ── Check: browser_search ───────────────────────────────────────────────────

check_browser_search() {
  local name="$1"
  local query_template="$2"
  local cat="$3"
  local weight="$4"

  # Expand placeholders in query template
  local query
  query="${query_template//\{brand\}/$BRAND}"
  query="${query//\{domain\}/$DOMAIN}"

  echo "  Building search query: $query" >&2

  # Use build-search-query.sh to construct the search URL
  local search_json
  search_json="$("$SCRIPT_DIR/build-search-query.sh" --query "$query" 2>/dev/null)" || search_json=""

  local search_url=""
  if [[ -n "$search_json" ]]; then
    search_url="$(echo "$search_json" | jq -r '.search_url // empty')"
  fi

  if [[ -z "$search_url" ]]; then
    # Fallback: construct manually
    local encoded_query
    encoded_query="$(url_encode "$query")"
    search_url="https://www.google.com/search?q=${encoded_query}&num=20"
  fi

  echo "  Search URL: $search_url" >&2
  echo "  => NEEDS BROWSER CHECK" >&2

  jq -n \
    --arg platform "$name" \
    --arg category "$cat" \
    --arg search_url "$search_url" \
    --arg check_method "browser_search" \
    --argjson weight "$weight" \
    '{
      platform: $platform,
      category: $category,
      status: "needs_browser_check",
      url: null,
      search_url: $search_url,
      check_method: $check_method,
      weight: $weight,
      nap_consistent: null
    }'
}

# ── Build platform list to check ─────────────────────────────────────────────

PLATFORMS_TO_CHECK=()

if [[ -n "$PLATFORM" ]]; then
  # Single platform mode
  found_platform=false
  for def in "${PLATFORM_DEFS[@]}"; do
    IFS='|' read -r p_name p_method p_url p_types p_cat p_weight <<< "$def"
    if [[ "$p_name" == "$PLATFORM" ]]; then
      PLATFORMS_TO_CHECK+=("$def")
      found_platform=true
      break
    fi
  done
  if [[ "$found_platform" == false ]]; then
    die_json "Unknown platform: $PLATFORM"
  fi
elif [[ -n "$CATEGORY" ]]; then
  # Category mode
  for def in "${PLATFORM_DEFS[@]}"; do
    IFS='|' read -r p_name p_method p_url p_types p_cat p_weight <<< "$def"
    if [[ "$p_cat" == "$CATEGORY" ]]; then
      PLATFORMS_TO_CHECK+=("$def")
    fi
  done
  if [[ ${#PLATFORMS_TO_CHECK[@]} -eq 0 ]]; then
    die_json "No platforms found for category: $CATEGORY"
  fi
fi

echo "Platforms to check: ${#PLATFORMS_TO_CHECK[@]}" >&2

# ── Run checks and collect results ───────────────────────────────────────────

RESULTS_FILE="$(mktemp)"
trap 'rm -f "$RESULTS_FILE"' EXIT

echo "[" > "$RESULTS_FILE"

first=true
for def in "${PLATFORMS_TO_CHECK[@]}"; do
  IFS='|' read -r p_name p_method p_url p_types p_cat p_weight <<< "$def"

  result="$(check_platform "$p_name" "$p_method" "$p_url" "$p_types" "$p_cat" "$p_weight")"

  if [[ "$first" == true ]]; then
    first=false
  else
    echo "," >> "$RESULTS_FILE"
  fi
  echo "$result" >> "$RESULTS_FILE"
done

echo "]" >> "$RESULTS_FILE"

# Output final JSON array (pretty-print with jq)
jq '.' "$RESULTS_FILE"
