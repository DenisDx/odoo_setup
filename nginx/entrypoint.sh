#!/usr/bin/env bash
set -euo pipefail

: "${DOMAIN:?DOMAIN is required}"

cert_dir="/etc/letsencrypt/live/${DOMAIN}"
fullchain="${cert_dir}/fullchain.pem"
privkey="${cert_dir}/privkey.pem"

if [[ -n "${EXTERNAL_CERTIFICATE:-}" ]]; then
  # External certificate mode: create symlinks from the full letsencrypt base tree.
  # EXTERNAL_CERTIFICATE must point to the letsencrypt BASE directory (e.g. /etc/letsencrypt),
  # mounted as /etc/external-cert-base. Relative symlinks inside live/domain/ will resolve
  # correctly because the full archive/ tree is present.
  ext_cert_dir="/etc/external-cert-base/live/${DOMAIN}"
  echo "External certificate mode: linking ${ext_cert_dir} → ${cert_dir}"
  mkdir -p "${cert_dir}"
  ln -sf "${ext_cert_dir}/fullchain.pem" "${fullchain}"
  ln -sf "${ext_cert_dir}/privkey.pem" "${privkey}"
else
  # Let's Encrypt / self-signed mode.
  if [[ ! -s "${fullchain}" || ! -s "${privkey}" ]]; then
    echo "No certificate for ${DOMAIN}. Generating a temporary self-signed certificate."
    mkdir -p "${cert_dir}"
    openssl req -x509 -nodes -newkey rsa:2048 \
      -days 1 \
      -keyout "${privkey}" \
      -out "${fullchain}" \
      -subj "/CN=${DOMAIN}"
  fi
fi

template_file="/etc/nginx/templates/odoo.conf.template"
target_file="/etc/nginx/conf.d/default.conf"

if [[ ! -f "${template_file}" ]]; then
  echo "Missing Nginx template: ${template_file}"
  exit 1
fi

envsubst '${DOMAIN} ${ODOO_UPSTREAM} ${NGINX_CLIENT_MAX_BODY_SIZE}' < "${template_file}" > "${target_file}"

exec "$@"
