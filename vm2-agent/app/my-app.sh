#!/usr/bin/env bash
# Sample app: proves secrets arrived via environment. Logs KEY NAMES only, never values.
set -u
echo "my-app started, secrets loaded:"
for k in DB_PASSWORD API_KEY; do
  if [ -n "${!k:-}" ]; then echo "  $k = set"; else echo "  $k = MISSING"; fi
done
exec sleep infinity
