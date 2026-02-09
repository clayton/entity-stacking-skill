#!/usr/bin/env bash
# extract-brand.sh -- Extract brand information from a website
#
# Usage:
#   ./extract-brand.sh --url <URL>
#
# Options:
#   --url URL   The website URL to analyze (required)
#
# Output:
#   JSON object to stdout with brand name, description, social profiles,
#   NAP (name/address/phone), Schema.org types, business type, and more.
#   Diagnostics and progress info go to stderr.
#
# Dependencies:
#   - curl, jq (checked by api.sh)
#   - grep, sed, awk (standard unix tools)
#
# Examples:
#   ./extract-brand.sh --url https://example.com
#   ./extract-brand.sh --url example.com

source "$(dirname "$0")/api.sh"

# ── Argument Parsing ─────────────────────────────────────────────────────────

URL=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --url)
      URL="${2:?'--url requires a value'}"
      shift 2
      ;;
    --help|-h)
      sed -n '2,/^$/s/^# //p' "$0" >&2
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

# ── Input Validation ─────────────────────────────────────────────────────────

if [[ -z "$URL" ]]; then
  die_json "No URL specified. Use --url <URL>"
fi

URL="$(normalize_url "$URL")"
DOMAIN="$(extract_domain "$URL")"

echo "Extracting brand info for: $URL (domain: $DOMAIN)" >&2

# ── Page Fetching ────────────────────────────────────────────────────────────

PAGES_CHECKED=()
HOMEPAGE_HTML=""
ABOUT_HTML=""
CONTACT_HTML=""

# Fetch homepage
echo "Fetching homepage: $URL" >&2
HOMEPAGE_HTML="$(curl_get "$URL" 2>/dev/null)" || true
PAGES_CHECKED+=("$URL")

# Fetch about page (try variants)
rate_limit_sleep
ABOUT_URL=""
for path in /about /about-us /about-us/; do
  candidate="${URL}${path}"
  echo "Trying about page: $candidate" >&2
  status="$(curl_head "$candidate")"
  if [[ "$status" == "200" ]]; then
    ABOUT_URL="$candidate"
    break
  fi
done

if [[ -n "$ABOUT_URL" ]]; then
  rate_limit_sleep
  echo "Fetching about page: $ABOUT_URL" >&2
  ABOUT_HTML="$(curl_get "$ABOUT_URL" 2>/dev/null)" || true
  PAGES_CHECKED+=("$ABOUT_URL")
else
  echo "No about page found." >&2
fi

# Fetch contact page (try variants)
rate_limit_sleep
CONTACT_URL=""
for path in /contact /contact-us; do
  candidate="${URL}${path}"
  echo "Trying contact page: $candidate" >&2
  status="$(curl_head "$candidate")"
  if [[ "$status" == "200" ]]; then
    CONTACT_URL="$candidate"
    break
  fi
done

if [[ -n "$CONTACT_URL" ]]; then
  rate_limit_sleep
  echo "Fetching contact page: $CONTACT_URL" >&2
  CONTACT_HTML="$(curl_get "$CONTACT_URL" 2>/dev/null)" || true
  PAGES_CHECKED+=("$CONTACT_URL")
else
  echo "No contact page found." >&2
fi

# Combine all HTML for broad searches
ALL_HTML="${HOMEPAGE_HTML}${ABOUT_HTML}${CONTACT_HTML}"

# ── Extraction Helpers ───────────────────────────────────────────────────────

extract_meta() {
  local html="$1"
  local property="$2"
  # Try property= first, then name=
  local value
  value="$(echo "$html" | grep -oi "<meta[^>]*property=[\"']${property}[\"'][^>]*>" | head -1 | sed -E 's/.*content=[\""]([^"]*)[\""].*/\1/')"
  if [[ -z "$value" ]]; then
    value="$(echo "$html" | grep -oi "<meta[^>]*name=[\"']${property}[\"'][^>]*>" | head -1 | sed -E 's/.*content=[\""]([^"]*)[\""].*/\1/')"
  fi
  echo "$value"
}

extract_title() {
  local html="$1"
  echo "$html" | grep -oi '<title[^>]*>[^<]*</title>' | head -1 | sed -E 's/<\/?title[^>]*>//g' | sed -E 's/\s*[-|].*$//' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

extract_ldjson_blocks() {
  local html="$1"
  echo "$html" | awk '
    BEGIN { IGNORECASE=1; capture=0; buf="" }
    /<script[^>]*type=[\"'\''"]application\/ld\+json[\"'\''"][^>]*>/ { capture=1; buf=""; next }
    capture && /<\/script>/ { print buf; capture=0; next }
    capture { buf = buf $0 }
  '
}

# ── 1. Brand Name ────────────────────────────────────────────────────────────

echo "Extracting brand name..." >&2

BRAND_NAME=""

# Check og:site_name
BRAND_NAME="$(extract_meta "$HOMEPAGE_HTML" "og:site_name")"

# Fallback: <title> tag (strip common suffixes)
if [[ -z "$BRAND_NAME" ]]; then
  BRAND_NAME="$(extract_title "$HOMEPAGE_HTML")"
fi

# Fallback: Schema.org "name" in ld+json
if [[ -z "$BRAND_NAME" ]]; then
  LDJSON="$(extract_ldjson_blocks "$HOMEPAGE_HTML")"
  if [[ -n "$LDJSON" ]]; then
    BRAND_NAME="$(echo "$LDJSON" | grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/"name"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')"
  fi
fi

echo "  Brand name: ${BRAND_NAME:-unknown}" >&2

# ── 2. Description ───────────────────────────────────────────────────────────

echo "Extracting description..." >&2

DESCRIPTION="$(extract_meta "$HOMEPAGE_HTML" "description")"
if [[ -z "$DESCRIPTION" ]]; then
  DESCRIPTION="$(extract_meta "$HOMEPAGE_HTML" "og:description")"
fi

echo "  Description: ${DESCRIPTION:0:80}..." >&2

# ── 3. Social Links ─────────────────────────────────────────────────────────

echo "Extracting social links..." >&2

SOCIAL_PATTERNS='linkedin\.com|facebook\.com|twitter\.com|x\.com|instagram\.com|youtube\.com|tiktok\.com|pinterest\.com|github\.com'

SOCIAL_LINKS="$(echo "$ALL_HTML" \
  | grep -oiE "href=[\"'][^\"']*($SOCIAL_PATTERNS)[^\"']*[\"']" \
  | sed -E "s/href=[\"']([^\"']*)[\"']/\1/" \
  | sort -u)" || true

echo "  Found $(echo "$SOCIAL_LINKS" | grep -c . || echo 0) social links" >&2

# ── 4. NAP Extraction (from contact page) ───────────────────────────────────

echo "Extracting NAP info..." >&2

NAP_NAME="$BRAND_NAME"
NAP_PHONE=""
NAP_ADDRESS=""
NAP_CITY=""
NAP_STATE=""
NAP_ZIP=""

CONTACT_SOURCE="${CONTACT_HTML:-$ALL_HTML}"

# Phone: look for tel: links first (most reliable)
NAP_PHONE="$(echo "$CONTACT_SOURCE" \
  | grep -oiE 'href=[\""]tel:[^"\"]*[\""]' \
  | head -1 \
  | sed -E 's/href=[\""]tel:([^"\"]*)[\""].*/\1/' \
  | sed -E 's/^[[:space:]]*//;s/[[:space:]]*$//' \
  | sed -E 's/^(\+?1[-.]?)?//' \
  | sed -E 's/[^0-9]//g')" || true

# Validate tel: result is exactly 10 digits (US phone)
if [[ -n "$NAP_PHONE" && ! "$NAP_PHONE" =~ ^[0-9]{10}$ ]]; then
  NAP_PHONE=""
fi

# Format as (XXX) XXX-XXXX if valid
if [[ -n "$NAP_PHONE" ]]; then
  NAP_PHONE="$(echo "$NAP_PHONE" | sed -E 's/([0-9]{3})([0-9]{3})([0-9]{4})/(\1) \2-\3/')"
fi

# Fallback: look for phone patterns near phone-related context
if [[ -z "$NAP_PHONE" ]]; then
  # Strip HTML tags, then look for phone patterns near keywords like "phone", "call", "tel", "fax"
  NAP_PHONE="$(echo "$CONTACT_SOURCE" \
    | sed 's/<[^>]*>/ /g' \
    | grep -iE '(phone|call|tel|fax|contact)[^0-9]{0,30}\(?[0-9]{3}\)[-. ]?[0-9]{3}[-. ]?[0-9]{4}' \
    | grep -oE '\(?[0-9]{3}\)[-. ]?[0-9]{3}[-. ]?[0-9]{4}' \
    | head -1)" || true
fi

# Last resort: match formatted phone numbers (must have parens or dashes to distinguish from random digits)
if [[ -z "$NAP_PHONE" ]]; then
  NAP_PHONE="$(echo "$CONTACT_SOURCE" \
    | sed 's/<[^>]*>/ /g' \
    | grep -oE '\([0-9]{3}\)[-. ]?[0-9]{3}[-. ][0-9]{4}' \
    | head -1)" || true
fi
if [[ -z "$NAP_PHONE" ]]; then
  NAP_PHONE="$(echo "$CONTACT_SOURCE" \
    | sed 's/<[^>]*>/ /g' \
    | grep -oE '[0-9]{3}-[0-9]{3}-[0-9]{4}' \
    | head -1)" || true
fi

# Address: try Schema.org PostalAddress first
LDJSON_ALL="$(extract_ldjson_blocks "$CONTACT_SOURCE")"

if [[ -n "$LDJSON_ALL" ]]; then
  # Try to extract PostalAddress fields from ld+json
  NAP_ADDRESS="$(echo "$LDJSON_ALL" | grep -o '"streetAddress"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/"streetAddress"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
  NAP_CITY="$(echo "$LDJSON_ALL" | grep -o '"addressLocality"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/"addressLocality"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
  NAP_STATE="$(echo "$LDJSON_ALL" | grep -o '"addressRegion"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/"addressRegion"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
  NAP_ZIP="$(echo "$LDJSON_ALL" | grep -o '"postalCode"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/"postalCode"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
fi

# Fallback: grep for common address patterns (street number + street name)
if [[ -z "$NAP_ADDRESS" ]]; then
  NAP_ADDRESS="$(echo "$CONTACT_SOURCE" \
    | sed 's/<[^>]*>//g' \
    | grep -oE '[0-9]+\s+[A-Z][a-zA-Z]+(\s+[A-Z][a-zA-Z]+)*\s+(St|Street|Ave|Avenue|Blvd|Boulevard|Dr|Drive|Rd|Road|Ln|Lane|Way|Ct|Court|Pl|Place|Pkwy|Parkway|Cir|Circle|Ste|Suite)[.,]?' \
    | head -1)" || true
fi

echo "  Phone: ${NAP_PHONE:-none}" >&2
echo "  Address: ${NAP_ADDRESS:-none}" >&2

# ── 5. Schema.org Types ─────────────────────────────────────────────────────

echo "Extracting Schema.org types..." >&2

LDJSON_HOME="$(extract_ldjson_blocks "$HOMEPAGE_HTML")"
LDJSON_ABOUT="$(extract_ldjson_blocks "$ABOUT_HTML")"
LDJSON_CONTACT="$(extract_ldjson_blocks "$CONTACT_HTML")"
LDJSON_COMBINED="${LDJSON_HOME}${LDJSON_ABOUT}${LDJSON_CONTACT}"

SCHEMA_TYPES="$(echo "$LDJSON_COMBINED" \
  | grep -oE '"@type"[[:space:]]*:[[:space:]]*"[^"]*"' \
  | sed -E 's/"@type"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/' \
  | sort -u)" || true

# Also handle @type arrays like "@type": ["Organization", "LocalBusiness"]
SCHEMA_TYPES_ARRAY="$(echo "$LDJSON_COMBINED" \
  | grep -oE '"@type"[[:space:]]*:[[:space:]]*\[[^]]*\]' \
  | grep -oE '"[A-Z][a-zA-Z]*"' \
  | tr -d '"' \
  | sort -u)" || true

SCHEMA_TYPES="$(printf '%s\n%s' "$SCHEMA_TYPES" "$SCHEMA_TYPES_ARRAY" | grep -v '^$' | sort -u)" || true

echo "  Schema types: ${SCHEMA_TYPES:-none}" >&2

# ── 6. Logo URL ──────────────────────────────────────────────────────────────

echo "Extracting logo URL..." >&2

LOGO_URL="$(extract_meta "$HOMEPAGE_HTML" "og:image")"

if [[ -z "$LOGO_URL" ]]; then
  LOGO_URL="$(echo "$LDJSON_HOME" \
    | grep -o '"logo"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | head -1 \
    | sed -E 's/"logo"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
fi

# Handle logo as object: "logo": { "url": "..." }
if [[ -z "$LOGO_URL" ]]; then
  LOGO_URL="$(echo "$LDJSON_HOME" \
    | grep -oA2 '"logo"' \
    | grep -o '"url"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | head -1 \
    | sed -E 's/"url"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/')" || true
fi

echo "  Logo: ${LOGO_URL:-none}" >&2

# ── 7. Industry Keywords ────────────────────────────────────────────────────

echo "Extracting industry keywords..." >&2

KEYWORDS_RAW="$(extract_meta "$HOMEPAGE_HTML" "keywords")"

echo "  Keywords: ${KEYWORDS_RAW:0:80}" >&2

# ── 8. Founding Year ─────────────────────────────────────────────────────────

echo "Extracting founding year..." >&2

FOUNDING_YEAR=""

# Try Schema.org foundingDate
FOUNDING_YEAR="$(echo "$LDJSON_COMBINED" \
  | grep -o '"foundingDate"[[:space:]]*:[[:space:]]*"[^"]*"' \
  | head -1 \
  | sed -E 's/"foundingDate"[[:space:]]*:[[:space:]]*"([^"]*)"/\1/' \
  | grep -oE '^[0-9]{4}')" || true

# Fallback: look for common patterns like "Founded in 2005" or "Since 2005"
if [[ -z "$FOUNDING_YEAR" ]]; then
  FOUNDING_YEAR="$(echo "$ALL_HTML" \
    | sed 's/<[^>]*>//g' \
    | grep -oiE '(founded|established|since|est\.?)\s+(in\s+)?[0-9]{4}' \
    | head -1 \
    | grep -oE '[0-9]{4}')" || true
fi

echo "  Founding year: ${FOUNDING_YEAR:-unknown}" >&2

# ── 9. Business Type Detection ──────────────────────────────────────────────

echo "Detecting business type..." >&2

LOCAL_SIGNALS=0
SAAS_SIGNALS=0

# Local signals
if [[ -n "$NAP_PHONE" ]]; then
  LOCAL_SIGNALS=$((LOCAL_SIGNALS + 1))
  echo "  Local signal: phone number found" >&2
fi

if [[ -n "$NAP_ADDRESS" ]]; then
  LOCAL_SIGNALS=$((LOCAL_SIGNALS + 1))
  echo "  Local signal: physical address found" >&2
fi

if echo "$SCHEMA_TYPES" | grep -qiE 'LocalBusiness|Restaurant|Store|Hotel|MedicalBusiness|LegalService|FinancialService|RealEstateAgent|Dentist|Physician|AutoDealer|BarOrPub'; then
  LOCAL_SIGNALS=$((LOCAL_SIGNALS + 1))
  echo "  Local signal: LocalBusiness schema type" >&2
fi

if echo "$ALL_HTML" | grep -qiE '(business.hours|opening.hours|hours.of.operation|our.hours|store.hours|office.hours|directions)'; then
  LOCAL_SIGNALS=$((LOCAL_SIGNALS + 1))
  echo "  Local signal: hours/directions reference" >&2
fi

if echo "$ALL_HTML" | grep -qiE '(maps\.google\.com|google\.com/maps|goo\.gl/maps)'; then
  LOCAL_SIGNALS=$((LOCAL_SIGNALS + 1))
  echo "  Local signal: Google Maps embed" >&2
fi

# SaaS signals
rate_limit_sleep
PRICING_STATUS="$(curl_head "${URL}/pricing")"
if [[ "$PRICING_STATUS" == "200" ]]; then
  SAAS_SIGNALS=$((SAAS_SIGNALS + 1))
  echo "  SaaS signal: /pricing page exists" >&2
fi

rate_limit_sleep
DOCS_STATUS="$(curl_head "${URL}/docs")"
if [[ "$DOCS_STATUS" == "200" ]]; then
  SAAS_SIGNALS=$((SAAS_SIGNALS + 1))
  echo "  SaaS signal: /docs page exists" >&2
fi

rate_limit_sleep
API_STATUS="$(curl_head "${URL}/api")"
if [[ "$API_STATUS" == "200" ]]; then
  SAAS_SIGNALS=$((SAAS_SIGNALS + 1))
  echo "  SaaS signal: /api page exists" >&2
fi

if echo "$SCHEMA_TYPES" | grep -qi 'SoftwareApplication'; then
  SAAS_SIGNALS=$((SAAS_SIGNALS + 1))
  echo "  SaaS signal: SoftwareApplication schema type" >&2
fi

if echo "$SOCIAL_LINKS" | grep -qi 'github\.com'; then
  SAAS_SIGNALS=$((SAAS_SIGNALS + 1))
  echo "  SaaS signal: GitHub link found" >&2
fi

# Determine business type
BUSINESS_TYPE="unknown"
if (( LOCAL_SIGNALS >= 3 && SAAS_SIGNALS < 3 )); then
  BUSINESS_TYPE="local"
elif (( SAAS_SIGNALS >= 3 && LOCAL_SIGNALS < 3 )); then
  BUSINESS_TYPE="saas"
elif (( LOCAL_SIGNALS >= 3 && SAAS_SIGNALS >= 3 )); then
  BUSINESS_TYPE="hybrid"
fi

echo "  Business type: $BUSINESS_TYPE (local=$LOCAL_SIGNALS, saas=$SAAS_SIGNALS)" >&2

# ── Build Output JSON ────────────────────────────────────────────────────────

echo "Building output JSON..." >&2

# Build social_profiles array
SOCIAL_JSON="[]"
if [[ -n "$SOCIAL_LINKS" ]]; then
  SOCIAL_JSON="$(echo "$SOCIAL_LINKS" | grep -v '^$' | jq -R . | jq -s .)"
fi

# Build schema_org_types array
SCHEMA_JSON="[]"
if [[ -n "$SCHEMA_TYPES" ]]; then
  SCHEMA_JSON="$(echo "$SCHEMA_TYPES" | grep -v '^$' | jq -R . | jq -s .)"
fi

# Build industry_keywords array
KEYWORDS_JSON="[]"
if [[ -n "$KEYWORDS_RAW" ]]; then
  KEYWORDS_JSON="$(echo "$KEYWORDS_RAW" | tr ',' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep -v '^$' | jq -R . | jq -s .)"
fi

# Build pages_checked array
PAGES_JSON="$(printf '%s\n' "${PAGES_CHECKED[@]}" | jq -R . | jq -s .)"

jq -n \
  --arg brand_name "$BRAND_NAME" \
  --arg domain "$DOMAIN" \
  --arg description "$DESCRIPTION" \
  --arg business_type "$BUSINESS_TYPE" \
  --arg nap_name "$NAP_NAME" \
  --arg nap_address "$NAP_ADDRESS" \
  --arg nap_phone "$NAP_PHONE" \
  --arg nap_city "$NAP_CITY" \
  --arg nap_state "$NAP_STATE" \
  --arg nap_zip "$NAP_ZIP" \
  --argjson social_profiles "$SOCIAL_JSON" \
  --argjson schema_org_types "$SCHEMA_JSON" \
  --arg logo_url "$LOGO_URL" \
  --argjson industry_keywords "$KEYWORDS_JSON" \
  --arg founding_year "$FOUNDING_YEAR" \
  --argjson local_signals "$LOCAL_SIGNALS" \
  --argjson saas_signals "$SAAS_SIGNALS" \
  --argjson pages_checked "$PAGES_JSON" \
  '{
    brand_name: $brand_name,
    domain: $domain,
    description: $description,
    business_type: $business_type,
    nap: {
      name: $nap_name,
      address: $nap_address,
      phone: $nap_phone,
      city: $nap_city,
      state: $nap_state,
      zip: $nap_zip
    },
    social_profiles: $social_profiles,
    schema_org_types: $schema_org_types,
    logo_url: $logo_url,
    industry_keywords: $industry_keywords,
    founding_year: $founding_year,
    local_signals: $local_signals,
    saas_signals: $saas_signals,
    pages_checked: $pages_checked
  }'
