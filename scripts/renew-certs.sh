#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Missing .env file. Create it from .env.example first."
  exit 1
fi

set -a
source .env
set +a

if [[ -n "${EXTERNAL_CERTIFICATE:-}" ]]; then
  echo "External certificate mode is active. Certbot renewal is not used."
  echo "Use scripts/check-external-cert.sh (via cron) to detect and apply cert changes."
  exit 0
fi

# Renew certificates and reload Nginx.
docker compose run --rm certbot renew --webroot --webroot-path /var/www/certbot --quiet
docker compose exec nginx nginx -s reload

echo "Renewal cycle completed."
