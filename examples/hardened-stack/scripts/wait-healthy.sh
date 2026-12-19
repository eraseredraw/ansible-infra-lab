#!/bin/sh
# `up -d` returns before the service is ready. Migrations must not run against
# a half-started app, so wait on a real Docker healthcheck.
set -eu

SERVICE=${1:?usage: wait-healthy.sh <service>}
CID="stack-${SERVICE}-1"
STATUS=missing

for _ in $(seq 1 60); do
  STATUS=$(docker inspect --format '{{.State.Health.Status}}' "$CID" 2>/dev/null || echo missing)
  if [ "$STATUS" = healthy ]; then
    echo "$SERVICE is healthy"
    exit 0
  fi
  sleep 2
done

echo "$SERVICE did not become healthy (last status: $STATUS)" >&2
docker compose ps >&2
exit 1
