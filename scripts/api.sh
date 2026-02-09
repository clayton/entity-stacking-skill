#!/usr/bin/env bash
# api.sh -- Shared foundation for entity-stacking-skill scripts
# Source this file from other scripts: source "$(dirname "$0")/api.sh"

set -euo pipefail

# ── Environment Loading ──────────────────────────────────────────────────────

load_env() {
  local env_files=(
    "$HOME/.claude/.env"
    "$HOME/.env"
    ".env"
  )
  for f in "${env_files[@]}"; do
    if [[ -f "$f" ]]; then
      set -a
      source "$f"
      set +a
      return 0
    fi
  done
  return 0
}

# ── Dependency Checks ────────────────────────────────────────────────────────

require_jq() {
  if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required but not installed. Install with: brew install jq" >&2
    exit 1
  fi
}

require_curl() {
  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required but not installed." >&2
    exit 1
  fi
}

# ── Error Handling ───────────────────────────────────────────────────────────

die_json() {
  local msg="${1:?}"
  echo "{\"error\": \"$msg\"}" >&2
  exit 1
}

# ── Configuration ────────────────────────────────────────────────────────────

ENTITY_STACKING_DEFAULT_SITE="${ENTITY_STACKING_DEFAULT_SITE:-${SEARCH_CONSOLE_DEFAULT_SITE:-}}"
ENTITY_STACKING_RATE_LIMIT="${ENTITY_STACKING_RATE_LIMIT:-2}"
ENTITY_STACKING_BROWSER_DELAY="${ENTITY_STACKING_BROWSER_DELAY:-8}"
ENTITY_STACKING_MAX_CHECKS="${ENTITY_STACKING_MAX_CHECKS:-50}"

# ── Rate Limiting ────────────────────────────────────────────────────────────

_check_count=0

rate_limit_sleep() {
  _check_count=$((_check_count + 1))
  if (( _check_count > ENTITY_STACKING_MAX_CHECKS )); then
    echo "Warning: Reached max checks limit (${ENTITY_STACKING_MAX_CHECKS}). Stopping." >&2
    exit 0
  fi
  if (( _check_count > 1 )); then
    echo "  [$_check_count / ${ENTITY_STACKING_MAX_CHECKS} checks] sleeping ${ENTITY_STACKING_RATE_LIMIT}s..." >&2
    sleep "$ENTITY_STACKING_RATE_LIMIT"
  fi
}

# ── User Agent Rotation ─────────────────────────────────────────────────────

_USER_AGENTS=(
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.2 Safari/605.1.15"
  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
)

get_user_agent() {
  local idx=$(( RANDOM % ${#_USER_AGENTS[@]} ))
  echo "${_USER_AGENTS[$idx]}"
}

# ── HTTP Helpers ─────────────────────────────────────────────────────────────

curl_get() {
  local url="${1:?}"
  local ua
  ua="$(get_user_agent)"
  curl -sS -L \
    --max-time 30 \
    --retry 2 \
    --retry-delay 3 \
    -H "User-Agent: $ua" \
    -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
    -H "Accept-Language: en-US,en;q=0.9" \
    "$url"
}

curl_head() {
  local url="${1:?}"
  local ua
  ua="$(get_user_agent)"
  local status
  status=$(curl -sS -o /dev/null -w "%{http_code}" \
    --max-time 15 \
    -I \
    -H "User-Agent: $ua" \
    "$url" 2>/dev/null) || true

  # Some servers reject HEAD requests; fall back to GET
  if [[ "$status" == "405" || -z "$status" ]]; then
    status=$(curl -sS -o /dev/null -w "%{http_code}" \
      --max-time 15 \
      -H "User-Agent: $ua" \
      "$url" 2>/dev/null) || true
  fi

  echo "$status"
}

# ── URL / String Helpers ─────────────────────────────────────────────────────

extract_domain() {
  local url="${1:?}"
  echo "$url" | sed -E 's|^https?://||; s|/.*$||; s|^www\.||'
}

normalize_url() {
  local url="${1:?}"
  # Ensure https:// prefix
  if [[ ! "$url" =~ ^https?:// ]]; then
    url="https://$url"
  fi
  # Strip trailing slash
  url="${url%/}"
  echo "$url"
}

url_encode() {
  local string="${1:?}"
  jq -rn --arg s "$string" '$s | @uri'
}

# ── Entity-Stacking Helpers ──────────────────────────────────────────────────

slugify() {
  local name="${1:?}"
  echo "$name" \
    | tr '[:upper:]' '[:lower:]' \
    | sed "s/['']//g" \
    | sed 's/[^a-z0-9]/-/g' \
    | sed 's/-\{2,\}/-/g' \
    | sed 's/^-//; s/-$//'
}

url_encode_brand() {
  local brand="${1:?}"
  jq -rn --arg s "$brand" '$s | @uri'
}

# ── Argument Parsing ─────────────────────────────────────────────────────────

parse_common_args() {
  local site=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --site)
        site="${2:?'--site requires a value'}"
        shift 2
        ;;
      *)
        shift
        ;;
    esac
  done
  if [[ -n "$site" ]]; then
    echo "$site"
  else
    echo "${ENTITY_STACKING_DEFAULT_SITE:-}"
  fi
}

get_target_site() {
  local site
  site="$(parse_common_args "$@")"
  if [[ -z "$site" ]]; then
    die_json "No site specified. Use --site <domain> or set ENTITY_STACKING_DEFAULT_SITE"
  fi
  echo "$site"
}

# ── Auto-initialize ─────────────────────────────────────────────────────────

load_env
require_jq
require_curl
