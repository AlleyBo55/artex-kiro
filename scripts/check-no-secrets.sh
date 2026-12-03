#!/usr/bin/env bash
# Fail if this checkout contains a secret. ARTEX/.env is not part of this repo.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
fail=0
while IFS= read -r -d '' f; do
  case "$f" in
    ./.git/*|./.artex/*|./out/*) continue ;;
  esac
  if grep -E -n -I \
    -e 'AKIA[0-9A-Z]{16}' \
    -e 'sk-ant-[A-Za-z0-9_-]{8,}' \
    -e 'sk-proj-[A-Za-z0-9_-]{8,}' \
    -e 'BEGIN (OPENSSH |RSA |EC )?PRIVATE KEY' \
    -e '(TOKEN|PASSWORD|SECRET|API_KEY)[[:space:]]*[:=][[:space:]]*[^[:space:]#"]{8,}' \
    "$f" >/dev/null; then
    printf 'secret-like line in %s\n' "$f" >&2
    fail=1
  fi
done < <(find . -type f -print0)
if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "no secrets in the checkout"
