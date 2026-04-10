#!/usr/bin/env bash
# Checks whether the external certificate has changed and reloads Nginx if so.
# Intended to run via cron when EXTERNAL_CERTIFICATE is set in .env.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  exit 0
fi

set -a
source .env
set +a

if [[ -z "${EXTERNAL_CERTIFICATE:-}" ]]; then
  # Not in external certificate mode — nothing to do.
  exit 0
fi

: "${DOMAIN:?DOMAIN is required in .env}"

CERT_FILE="${EXTERNAL_CERTIFICATE}/live/${DOMAIN}/fullchain.pem"
STATE_FILE="${ROOT_DIR}/data/external-cert.sha256"

if [[ ! -f "$CERT_FILE" ]]; then
  echo "ERROR: Certificate file not found: $CERT_FILE" >&2
  exit 1
fi

CURRENT_SHA=$(sha256sum "$CERT_FILE" | awk '{print $1}')

if [[ -f "$STATE_FILE" ]]; then
  STORED_SHA=$(cat "$STATE_FILE")
  if [[ "$CURRENT_SHA" == "$STORED_SHA" ]]; then
    # Certificate unchanged.
    exit 0
  fi
  echo "$(date -Iseconds) Certificate changed, reloading Nginx..."
fi

echo "$CURRENT_SHA" > "$STATE_FILE"
docker compose -f "$ROOT_DIR/docker-compose.yml" exec nginx nginx -s reload
echo "$(date -Iseconds) Nginx reloaded due to certificate change."
