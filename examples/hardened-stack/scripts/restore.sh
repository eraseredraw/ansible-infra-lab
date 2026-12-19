#!/bin/sh
# Restore from a compressed backup. Destructive: requires explicit confirmation.
set -eu

FILE=${1:?usage: restore.sh <backups/db-*.sql.gz>}
[ -f "$FILE" ] || { echo "no such backup: $FILE" >&2; exit 1; }

printf 'This replaces the current database from %s. Type YES to continue: ' "$FILE"
read -r ANSWER
[ "$ANSWER" = YES ] || { echo "aborted"; exit 1; }

gzip -cd "$FILE" | docker compose exec -T database \
  sh -c 'mariadb -u root -p"$DB_ROOT_PASSWORD"'
echo "restore complete: $FILE"
