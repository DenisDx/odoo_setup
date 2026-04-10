#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Missing .env file. Create it from .env.example first."
  exit 1
fi

set -a
source .env
set +a

: "${DOMAIN:?DOMAIN is required in .env}"
: "${LETSENCRYPT_EMAIL:?LETSENCRYPT_EMAIL is required in .env}"

if [[ -n "${EXTERNAL_CERTIFICATE:-}" ]]; then
  echo "External certificate mode is active (EXTERNAL_CERTIFICATE is set). Certbot is not used."
  exit 0
fi

# Request a production certificate using webroot challenge served by Nginx.
docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path /var/www/certbot \
  --non-interactive \
  --agree-tos \
  --email "${LETSENCRYPT_EMAIL}" \
  --no-eff-email \
  -d "${DOMAIN}"

# Reload Nginx so it starts using the real certificate.
docker compose exec nginx nginx -s reload

echo "Certificate issued for ${DOMAIN} and Nginx reloaded."
