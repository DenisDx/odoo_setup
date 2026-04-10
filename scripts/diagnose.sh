#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Missing .env file. Create it from .env.example first."
  exit 1
fi

set -a
source .env
set +a

echo "=== docker compose ps ==="
docker compose ps

echo ""
echo "=== health checks ==="
if curl -fsS "http://127.0.0.1:${NGINX_HTTP_PORT}/web/login" >/dev/null; then
  echo "HTTP endpoint is reachable on port ${NGINX_HTTP_PORT}."
else
  echo "HTTP endpoint check failed on port ${NGINX_HTTP_PORT}."
fi

if curl -kfsS "https://127.0.0.1:${NGINX_HTTPS_PORT}/web/login" >/dev/null; then
  echo "HTTPS endpoint is reachable on port ${NGINX_HTTPS_PORT}."
else
  echo "HTTPS endpoint check failed on port ${NGINX_HTTPS_PORT}."
fi

echo ""
echo "=== recent logs (last 50 lines) ==="
docker compose logs --tail=50 db odoo nginx
