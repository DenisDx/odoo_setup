#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .env ]]; then
  echo "Missing .env file. Create it from .env.example first."
  exit 1
fi

set -a
source .env
set +a

backup_dir="${DATA_ROOT}/backups"
mkdir -p "${backup_dir}"

timestamp="$(date +%Y%m%d_%H%M%S)"
backup_file="${backup_dir}/postgres_${POSTGRES_DB}_${timestamp}.sql.gz"

# Stream pg_dump from the running database container and compress it.
docker compose exec -T db pg_dump -U "${POSTGRES_USER}" "${POSTGRES_DB}" | gzip > "${backup_file}"

echo "Database backup created: ${backup_file}"
