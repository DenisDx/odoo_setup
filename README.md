# Odoo Stack (Docker + Nginx + Certbot)

This project provides a production-oriented Odoo stack with:
- Official Odoo image
- PostgreSQL
- Nginx reverse proxy
- TLS certificates from Let's Encrypt
- Persistent local storage fully inside this repository directory

Published host ports:
- HTTPS: `5443`
- HTTP: `5080` (kept available, no forced redirect)
- PostgreSQL: configurable `5xxx` port (default `55432`)

## Project layout

- `docker-compose.yml`: all services and volumes
- `.env.example`: complete template with all global settings
- `config/nginx/odoo.conf.template`: Nginx reverse proxy config with security headers
- `nginx/`: custom Nginx image bootstrap (temporary self-signed cert on first start)
- `scripts/`: operational scripts (init, certs, diagnostics, backup/restore)
- `addons/custom/`: custom Odoo addons directory

## Prerequisites

- Docker Engine with Docker Compose plugin
- Public DNS A-record for `DOMAIN` pointing to this host
- Host firewall/router forwarding for `5443` and optionally `5080`

## Install from scratch

1. Create environment file:

```bash
cp .env.example .env
```

2. Edit `.env` and set at least:
- `POSTGRES_PASSWORD`
- `ODOO_MASTER_PASSWORD`
- `LETSENCRYPT_EMAIL`
- `DOMAIN`

3. Start core services:

```bash
bash scripts/init.sh
```

4. Issue a real Let's Encrypt certificate:

```bash
bash scripts/issue-cert.sh
```

5. Open Odoo:
- `https://<DOMAIN>:5443`
- `http://<DOMAIN>:5080`

## Certificate auto-renewal (cron)

Add a host cron task:

```cron
15 3 * * * cd /home/denis/odoo && /usr/bin/bash scripts/renew-certs.sh >> /home/denis/odoo/logs/cert-renew.log 2>&1
```

This runs `certbot renew` and then reloads Nginx.

## External system certificate

If TLS is already managed on the host (e.g. by a corporate CA or a system-level certbot),
you can point Nginx directly to those files instead of using the built-in certbot workflow.

### Configuration

1. In `.env`, set `EXTERNAL_CERTIFICATE` to the host directory that contains
   `fullchain.pem` and `privkey.pem`:

   ```env
   EXTERNAL_CERTIFICATE=/etc/letsencrypt/live/example.myserver.com
   ```

2. Restart Nginx so it picks up the new symlinks:

   ```bash
   docker compose restart nginx
   ```

3. When `EXTERNAL_CERTIFICATE` is set, `issue-cert.sh` and `renew-certs.sh` exit
   immediately without touching certbot.

### Automatic reload on cert change (cron)

Add a cron entry that calls `scripts/check-external-cert.sh` on the host. The script
computes a SHA-256 checksum of `fullchain.pem`; if it differs from the stored value,
Nginx is reloaded automatically:

```cron
*/15 * * * * cd /home/denis/odoo && /usr/bin/bash scripts/check-external-cert.sh >> /home/denis/odoo/logs/cert-renew.log 2>&1
```

The checksum state is stored in `data/external-cert.sha256`.

## Diagnostic and health commands

General diagnostics:

```bash
bash scripts/diagnose.sh
```

Service status:

```bash
docker compose ps
```

Tail logs:

```bash
docker compose logs -f db odoo nginx
```

HTTP check:

```bash
curl -I http://127.0.0.1:5080/web/login
```

HTTPS check:

```bash
curl -kI https://127.0.0.1:5443/web/login
```

## Backup and restore

### Database backup (SQL dump)

Create compressed dump:

```bash
bash scripts/backup-db.sh
```

Restore from dump:

```bash
bash scripts/restore-db.sh ./data/backups/postgres_odoo_YYYYmmdd_HHMMSS.sql.gz
```

### File-level backup

Persisted data directories are under `DATA_ROOT` and `LOG_ROOT` from `.env`.
Typical backup targets:
- `${DATA_ROOT}/postgres`
- `${DATA_ROOT}/odoo`
- `${DATA_ROOT}/letsencrypt`
- `${ADDONS_ROOT}`

## Security notes

- Do not commit `.env` to Git.
- Replace placeholder passwords before first production run.
- Keep host OS and Docker packages updated.


# How to use
initial odoo login: admin:admin