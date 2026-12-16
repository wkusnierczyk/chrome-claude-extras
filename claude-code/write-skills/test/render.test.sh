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

# Long unbroken text in a paragraph, a list item and inline code wraps inside
# the right margin (A4 is 595pt wide; the margin is 18mm, about 51pt).
for mark in ZQPEND ZQLEND ZQCEND; do
  right=$(osascript -l JavaScript -e 'ObjC.import("Quartz");
    function run(argv) {
      const doc = $.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(argv[0]));
      const sel = doc.findStringWithOptions(argv[1], 0);
      if (sel.count === 0) return -1;
      const s = sel.objectAtIndex(0), p = s.pages.objectAtIndex(0), b = s.boundsForPage(p);
      return Math.round(b.origin.x + b.size.width);
    }' "$pdf" "$mark" 2>/dev/null)
  [ "${right:--1}" -ge 0 ] || fail "$mark missing from the PDF: the text was cut off at the page edge"
  [ "$right" -le 546 ] || fail "$mark ends at x=$right, past the right margin (546)"
done
echo "long text: inside the margin"

"$render" "$here/fixture.html" "$pdf" >/dev/null 2>&1
code=$?
[ "$code" -eq 2 ] || fail "second run to an existing file exited $code, expected 2"

# A browser that is found but cannot print does not stop the search: with
# CHROME pointing at one that fails, the next candidate still prints.
pdf2="$OUT/fixture-fallback.pdf"
rm -f "$pdf2"
used2=$(CHROME=/usr/bin/false "$render" "$here/fixture.html" "$pdf2") || fail "a failing CHROME stopped the search (exit $?)"
[ -s "$pdf2" ] || fail "no PDF written after a failing CHROME"
echo "after a failing CHROME: $used2"

# Nothing is left behind next to the PDF.
leftover=$(find "$OUT" -name '.render-*' | head -1)
[ -z "$leftover" ] || fail "temporary file left behind: $leftover"

sips -s format png "$pdf" --out "$OUT/page-1.png" >/dev/null 2>&1 && echo "page image: $OUT/page-1.png"
echo PASS
