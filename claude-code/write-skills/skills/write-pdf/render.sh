#!/bin/sh
# Prints an HTML file to PDF: weasyprint if Python has it, else headless Chrome.
# Usage: render.sh <in.html> <out.pdf>
# Prints the renderer used. Exits 2 if <out.pdf> exists (never overwrites),
# 3 if neither renderer is available, 1 if rendering fails.
set -u
[ $# -eq 2 ] || { echo "usage: render.sh <in.html> <out.pdf>" >&2; exit 1; }
in=$1 out=$2
[ -f "$in" ] || { echo "no such file: $in" >&2; exit 1; }
[ -e "$out" ] && { echo "exists, not overwritten: $out" >&2; exit 2; }
abs_in=$(cd "$(dirname "$in")" && pwd)/$(basename "$in")

if python3 -c 'import weasyprint' 2>/dev/null; then
  python3 -c 'import sys, weasyprint; weasyprint.HTML(sys.argv[1]).write_pdf(sys.argv[2])' "$abs_in" "$out" || exit 1
  echo weasyprint
  exit 0
fi

for c in "${CHROME:-}" "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" google-chrome google-chrome-stable chromium chromium-browser; do
  [ -n "$c" ] || continue
  if [ -x "$c" ] || command -v "$c" >/dev/null 2>&1; then
    # A throwaway profile, so a Chrome already running is left alone.
    profile=$(mktemp -d)
    "$c" --headless --disable-gpu --no-pdf-header-footer --user-data-dir="$profile" \
      --print-to-pdf="$out" "file://$abs_in" >/dev/null 2>&1
    rm -rf "${profile:?}"
    [ -s "$out" ] || { echo "chrome did not write $out" >&2; exit 1; }
    echo chrome
    exit 0
  fi
done
echo "no renderer: neither weasyprint nor Chrome/Chromium found" >&2
exit 3
