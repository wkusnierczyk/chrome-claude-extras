#!/bin/sh
# Prints an HTML file to PDF: weasyprint if Python has it, else headless Chrome.
# Usage: render.sh <in.html> <out.pdf>
# Prints the renderer used. Exits 2 if <out.pdf> exists (never overwrites),
# 3 if neither renderer is available, 1 if every available one failed.
set -u
[ $# -eq 2 ] || { echo "usage: render.sh <in.html> <out.pdf>" >&2; exit 1; }
in=$1 out=$2
[ -f "$in" ] || { echo "no such file: $in" >&2; exit 1; }
[ -e "$out" ] && { echo "exists, not overwritten: $out" >&2; exit 2; }
abs_in=$(cd "$(dirname "$in")" && pwd)/$(basename "$in")

# Renderers write to a temporary file beside <out.pdf>; the final name is then
# taken with ln, which fails if the name exists, so a print running at the
# same time is never overwritten.
tmp=$(mktemp "$(dirname "$out")/.render-XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT
finish() {
  [ -s "$tmp" ] || return 1
  ln "$tmp" "$out" 2>/dev/null || { echo "exists, not overwritten: $out" >&2; exit 2; }
  echo "$1"
  exit 0
}

found=
if python3 -c 'import weasyprint' 2>/dev/null; then
  found=1
  python3 -c 'import sys, weasyprint; weasyprint.HTML(sys.argv[1]).write_pdf(sys.argv[2])' "$abs_in" "$tmp" &&
    finish weasyprint
  echo "weasyprint failed; trying Chrome" >&2
  : > "$tmp"
fi

# Chrome will not start as root (often the case in sandboxes) without this.
no_sandbox=
[ "$(id -u)" -eq 0 ] && no_sandbox=--no-sandbox

for c in "${CHROME:-}" "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" google-chrome google-chrome-stable chromium chromium-browser; do
  [ -n "$c" ] || continue
  if [ -x "$c" ] || command -v "$c" >/dev/null 2>&1; then
    found=1
    # A throwaway profile, so a Chrome already running is left alone.
    profile=$(mktemp -d)
    "$c" --headless --disable-gpu --no-pdf-header-footer $no_sandbox --user-data-dir="$profile" \
      --print-to-pdf="$tmp" "file://$abs_in" >/dev/null 2>&1
    rm -rf "${profile:?}"
    finish chrome
    echo "$c did not print; trying the next browser" >&2
    : > "$tmp"
  fi
done
[ -n "$found" ] && { echo "every renderer found failed" >&2; exit 1; }
echo "no renderer: neither weasyprint nor Chrome/Chromium found" >&2
exit 3
