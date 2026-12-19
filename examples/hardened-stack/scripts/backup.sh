#!/bin/sh
# Backup BEFORE migration, with retention. Runs inside the container so
# credentials are never exported to the CI host.
set -eu

STAMP=$(date +%Y%m%d%H%M%S)
mkdir -p backups
docker compose exec -T database \
  sh -c 'mariadb-dump -u "$MARIADB_USER" -p"$MARIADB_PASSWORD" --all-databases --single-transaction' \
  > "backups/db-$STAMP.sql"
gzip "backups/db-$STAMP.sql"
find backups -name 'db-*.sql.gz' -mtime +14 -delete
echo "backup written: backups/db-$STAMP.sql.gz"
