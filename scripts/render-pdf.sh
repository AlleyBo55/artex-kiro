#!/usr/bin/env bash
# Print the report with Chrome. The HTML draws its own header, so Chrome's is off.
set -euo pipefail
html="${1:?html path}"
pdf="${2:?pdf path}"
html="$(cd "$(dirname "$html")" && pwd)/$(basename "$html")"
mkdir -p "$(dirname "$pdf")"
pdf="$(cd "$(dirname "$pdf")" && pwd)/$(basename "$pdf")"
chrome=""
for c in \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "/usr/bin/google-chrome" \
  "/usr/bin/chromium" \
  "/usr/bin/chromium-browser"
do
  if [ -x "$c" ]; then chrome="$c"; break; fi
done
[ -n "$chrome" ] || { printf 'Chrome or Chromium not found\n' >&2; exit 1; }
"$chrome" --headless=new --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$pdf" "file://$html"
printf 'wrote %s\n' "$pdf"
