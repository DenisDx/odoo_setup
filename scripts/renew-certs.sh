#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Missing .env file. Create it from .env.example first."
  exit 1
fi

# Renew certificates and reload Nginx.
docker compose run --rm certbot renew --webroot --webroot-path /var/www/certbot --quiet
docker compose exec nginx nginx -s reload

echo "Renewal cycle completed."
