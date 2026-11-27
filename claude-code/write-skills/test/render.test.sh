#!/bin/sh
# Renders the fixture with write-pdf's render.sh and checks the result.
# Leaves page-1.png in $OUT for a look: Polish letters, "1 / N" at the foot,
# the code line, URL and table inside the margins.
set -u
here=$(cd "$(dirname "$0")" && pwd)
render="$here/../skills/write-pdf/render.sh"
OUT=${OUT:-$(mktemp -d)}
pdf="$OUT/fixture.pdf"
rm -f "$pdf"
fail() { echo "FAIL: $*"; exit 1; }

used=$("$render" "$here/fixture.html" "$pdf") || fail "render.sh exited $?"
echo "renderer: $used"
[ -s "$pdf" ] || fail "no PDF written"
# PDFKit through JavaScript for Automation (macOS), so nothing to install.
pages=$(osascript -l JavaScript -e 'ObjC.import("Quartz");
  function run(argv) { return $.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(argv[0])).pageCount; }' "$pdf" 2>/dev/null)
[ "$pages" -ge 3 ] || fail "expected at least 3 pages, got $pages"
echo "pages: $pages"

"$render" "$here/fixture.html" "$pdf" >/dev/null 2>&1
code=$?
[ "$code" -eq 2 ] || fail "second run to an existing file exited $code, expected 2"

sips -s format png "$pdf" --out "$OUT/page-1.png" >/dev/null 2>&1 && echo "page image: $OUT/page-1.png"
echo PASS
