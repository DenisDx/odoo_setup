#!/usr/bin/env bash
set -euo pipefail

: "${DOMAIN:?DOMAIN is required}"

cert_dir="/etc/letsencrypt/live/${DOMAIN}"
fullchain="${cert_dir}/fullchain.pem"
privkey="${cert_dir}/privkey.pem"

if [[ ! -s "${fullchain}" || ! -s "${privkey}" ]]; then
  echo "No certificate for ${DOMAIN}. Generating a temporary self-signed certificate."
  mkdir -p "${cert_dir}"
  openssl req -x509 -nodes -newkey rsa:2048 \
    -days 1 \
    -keyout "${privkey}" \
    -out "${fullchain}" \
    -subj "/CN=${DOMAIN}"
fi

template_file="/etc/nginx/templates/odoo.conf.template"
target_file="/etc/nginx/conf.d/default.conf"

if [[ ! -f "${template_file}" ]]; then
  echo "Missing Nginx template: ${template_file}"
  exit 1
fi

envsubst '${DOMAIN} ${ODOO_UPSTREAM} ${NGINX_CLIENT_MAX_BODY_SIZE}' < "${template_file}" > "${target_file}"

exec "$@"
