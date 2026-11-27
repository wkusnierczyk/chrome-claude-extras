---
name: write-pdf
description: Write a chat reply up as a clear, readable PDF document (A4, page numbers), printed from HTML and checked before it is handed over. Use when asked to use the write-pdf skill, or to write a reply (or other content) up as a PDF document or .pdf file.
---

# write-pdf

Turn a reply into a document someone reads on its own, then print it to PDF and check it.

## 1. Write the document

- Give it a title that says what the document is about (not "Your reply" or "Summary").
- Organise it into sections with headings. Restructure where that reads better as a document;
  short replies may need only a title and a few paragraphs.
- Drop conversational asides ("Sure!", "Let me know if…", offers of further help) and references
  to earlier messages ("as I said above", "your last question").
- Keep the content and the conclusions: do not add claims, and do not drop facts, numbers, caveats,
  code or links.

## 2. Make it HTML

Write one self-contained HTML file: `<!doctype html>`, `<meta charset="utf-8">`, the title in
`<title>` and `<h1>`, sections as `<h2>`/`<h3>`, and the full text of [`style.css`](style.css)
(in this skill's folder) inlined in a `<style>` element. No external stylesheets, scripts or fonts.
Use `<pre><code>` for code, real `<table>`s for tables, and `<a href>` for links.

## 3. Name it and choose where it goes

- File name: the title as an ASCII slug: lower case, letters and digits, words joined by `-`,
  at most 60 characters, cut at a word boundary. Transliterate letters with diacritics
  (ł → l, ß → ss, ø → o) and drop other characters. Example:
  `Zażółć gęślą jaźń: notes!` → `zazolc-gesla-jazn-notes.pdf`.
- In a claude.ai chat: the folder whose files are shown to the user as downloads
  (`/mnt/user-data/outputs/`).
- In Claude Code (a terminal, or a Code session on claude.ai/code): `~/Downloads/`. Never the
  repository or working directory.
- Never overwrite: if the name is taken, add `-2`, `-3`, … before `.pdf`.

## 4. Print it

Write the HTML to a temporary file, then run [`render.sh`](render.sh) from this skill's folder:

```sh
sh <skill folder>/render.sh /tmp/<slug>.html <destination>/<slug>.pdf
```

It uses weasyprint when Python has it, otherwise headless Chrome or Chromium (with a throwaway
profile, so a running Chrome is left alone), and prints which one it used. Exit codes:
`2` the PDF already exists (choose the next free name), `3` no renderer found, `1` rendering failed.

On `3`: build the same document with reportlab (Platypus: `SimpleDocTemplate` on A4 with the same
margins, `Paragraph`s, `Preformatted` for code, `Table`s, page numbers drawn in `onPage`).
Register a TrueType font with full Unicode coverage (DejaVu Sans or Noto Sans) first: the built-in
Helvetica has no ł, ż, ś and the like. If reportlab is missing too, say so and offer the HTML file.

## 5. Check it before handing it over

- The PDF exists and has at least one page.
- Look at an image of page 1 (`pdftoppm -png -r 80 -f 1 -l 1`, `pypdfium2`, or on macOS
  `sips -s format png <pdf> --out page-1.png`), and of the last page if there are several. Check:
  the title, no text cut off at the margins, no missing-glyph boxes, page numbers at the foot.
- If anything is wrong, fix the HTML and print it again under the same name (remove the faulty PDF
  first).

## 6. Hand it over

In a chat, present the file. In Claude Code, give its full path. Say in one line what the document
contains; do not repeat its text in the reply.
