#!/usr/bin/env bash
set -euo pipefail

# Create local persistent directories required by compose services.
mkdir -p \
  "${DATA_ROOT:-./data}/postgres" \
  "${DATA_ROOT:-./data}/odoo" \
  "${DATA_ROOT:-./data}/letsencrypt" \
  "${DATA_ROOT:-./data}/certbot-www" \
  "${ADDONS_ROOT:-./addons/custom}" \
  "${LOG_ROOT:-./logs}/nginx" \
  "${LOG_ROOT:-./logs}/odoo" \
  "${LOG_ROOT:-./logs}/postgres"

# Build and start all core services.
docker compose up -d --build db odoo nginx

echo "Core services are up."
echo "Use scripts/issue-cert.sh to request a real Let's Encrypt certificate."
