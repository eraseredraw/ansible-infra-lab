#!/bin/sh
# Assert the hardening invariants that are easy to regress.
# Usage: ./scripts/verify.sh [docker-compose.yml]
set -eu

FILE=${1:-docker-compose.yml}
CONFIG=$(docker compose -f "$FILE" config)
FAILED=0

expect_absent() {
  label=$1
  pattern=$2
  if printf '%s\n' "$CONFIG" | grep -Eiq "$pattern"; then
    echo "FAIL: $label"
    FAILED=1
  else
    echo "ok: $label"
  fi
}

expect_present() {
  label=$1
  pattern=$2
  if printf '%s\n' "$CONFIG" | grep -Eiq "$pattern"; then
    echo "ok: $label"
  else
    echo "FAIL: $label"
    FAILED=1
  fi
}

expect_absent "no :latest images" 'image: .*:latest'
expect_absent "no published DB/cache ports" '(3306|6379)'
if grep -Eiq 'password:[[:space:]]*[A-Za-z0-9]' "$FILE"; then
  echo "FAIL: no hardcoded password in source"
  FAILED=1
else
  echo "ok: no hardcoded password in source"
fi
expect_present "named database volume" 'db_data'
expect_present "internal data network" 'internal: true'

HEALTHCHECKS=$(printf '%s\n' "$CONFIG" | grep -ci 'healthcheck:' || true)
if [ "$HEALTHCHECKS" -ge 3 ]; then
  echo "ok: $HEALTHCHECKS healthchecks"
else
  echo "FAIL: only $HEALTHCHECKS healthchecks"
  FAILED=1
fi

if [ "$FAILED" -ne 0 ]; then
  echo "policy check FAILED: $FILE" >&2
  exit 1
fi

echo "policy check passed: $FILE"
