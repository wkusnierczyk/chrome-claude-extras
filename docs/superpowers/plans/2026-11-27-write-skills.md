# Write Skills Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Two Claude skills, `write-pdf` and `write-md`, that hold the recipe behind the ✎ .pdf and ✎ .md buttons, shipped as a plugin, with the buttons naming them.

**Architecture:** A plugin `claude-code/write-skills/` in the existing marketplace holds one folder per skill. `write-pdf` has Claude write HTML with a bundled stylesheet and print it with a bundled script (weasyprint, else headless Chrome), then check the result. The extension's prompts name the skill and keep today's sentence as the fallback.

**Tech Stack:** Claude skills (`SKILL.md`), HTML/CSS (`@page` margin boxes), POSIX shell, weasyprint / headless Chrome, the extension's plain JS.

**Spec:** `docs/superpowers/specs/2026-11-27-write-skills-design.md`

## Global Constraints

- Skill names exactly `write-pdf` and `write-md`; plugin name `write-skills`.
- Nothing may need installing on the owner's Mac (it has Chrome 158, no weasyprint, reportlab, pandoc or typst).
- PDF: A4, comfortable margins, readable body text, page numbers at the foot of each page. No header, no fixed brand fonts.
- Editorial rules (both): a title and sections; drop conversational asides and references to earlier messages; keep the reply's content and conclusions.
- Files are named after the title (an ASCII slug). In a Code session they go to `~/Downloads/`, never the repository; in a chat, as a file in the chat.
- Buttons: prompt = "Use the write-<fmt> skill to …" + today's sentence. The ⤓ .md download button is unchanged.
- No issue numbers in commit subjects; every commit has a body.

## Review Focus

1. **Non-ASCII text** (the owner writes Polish: ą, ł, ż…): renders in the PDF with no missing glyphs. → Task 1, fixture contains Polish text, checked in the page image.
2. **Wide content** (code blocks, long URLs, wide tables): stays inside the A4 page, wrapped, not cut off. → Task 1, fixture has a 200-char code line and a 6-column table.
3. **Chrome already running** with the owner's profile: the headless print must not attach to it or fail on the profile lock. → Task 1, script uses a throwaway `--user-data-dir`; verified while Chrome is open.
4. **Title that slugs badly** (diacritics, punctuation, emoji, very long): gives a clean ASCII name, at most 60 characters. → Task 1 and 2, rule stated in each `SKILL.md` with an example (`Zażółć gęślą jaźń: notes!` → `zazolc-gesla-jazn-notes`).
5. **File already exists** in `~/Downloads/`: not overwritten; `-2`, `-3`… appended. → Rule in both `SKILL.md`s; Task 1's script refuses to overwrite.

---

### Task 1: The plugin and `write-pdf`

**Files:**
- Create: `claude-code/write-skills/.claude-plugin/plugin.json` (name `write-skills`, version `0.1.0`, description as for the marketplace)
- Create: `claude-code/write-skills/skills/write-pdf/SKILL.md`
- Create: `claude-code/write-skills/skills/write-pdf/style.css`
- Create: `claude-code/write-skills/skills/write-pdf/render.sh` (executable)
- Create: `claude-code/write-skills/skills/write-pdf/fixture.html` (test input; kept, the README mentions it for trying the renderer)
- Modify: `.claude-plugin/marketplace.json` (second entry, `source: "./claude-code/write-skills"`)

**Interfaces:**
- Produces: `render.sh <in.html> <out.pdf>` → exit 0 and prints the renderer used (`weasyprint` or `chrome`); exit 2 if `out.pdf` exists; exit 3 if no renderer is found (the skill then falls back to reportlab, writing the same sections as plain flowables).
- Produces: `style.css`, which `SKILL.md` tells Claude to inline into the HTML's `<style>` (one self-contained file, so the chat sandbox needs no paths).

- [ ] **Step 1: Write the fixture** — `fixture.html` links `style.css`, has an `<h1>` title, three `<h2>` sections, Polish text with ą ć ę ł ń ó ś ź ż, a 200-character line in `<pre><code>`, a 6-column `<table>`, a long URL, and enough paragraphs for at least 3 A4 pages.

- [ ] **Step 2: Run the renderer before it exists**

Run: `claude-code/write-skills/skills/write-pdf/render.sh fixture.html /tmp/x.pdf`
Expected: FAIL, no such file.

- [ ] **Step 3: Write `style.css`**: `@page { size: A4; margin: 20mm 18mm 22mm; @bottom-center { content: counter(page) " / " counter(pages); font-size: 9pt; color: #666; } }`; system sans-serif stack, body 11pt, line-height 1.45; `pre` with `white-space: pre-wrap; overflow-wrap: anywhere`; tables `width: 100%; table-layout: fixed`, cells `overflow-wrap: anywhere`; `a` with `overflow-wrap: anywhere`; `h2` with `break-after: avoid`.

- [ ] **Step 4: Write `render.sh`**: refuse an existing output (exit 2); if `python3 -c 'import weasyprint'` works, use it; else the first Chrome found among `$CHROME`, `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`, `google-chrome`, `chromium`, `chromium-browser`, run with `--headless --disable-gpu --no-pdf-header-footer --user-data-dir="$(mktemp -d)" --print-to-pdf="$out" "file://$abs_in"`; else exit 3. Print the renderer's name.

- [ ] **Step 5: Render the fixture with Chrome open**

Run: `render.sh fixture.html "$TMP/f.pdf" && sips -s format png "$TMP/f.pdf" --out "$TMP/f.png" && mdls -name kMDItemNumberOfPages "$TMP/f.pdf"`
Expected: prints `chrome`; at least 3 pages; the PNG (look at it) shows Polish letters, page number `1 / N` at the foot, code line and table inside the margins. A second run to the same path exits 2.

- [ ] **Step 6: Write `SKILL.md`**: frontmatter `name: write-pdf`, a description that triggers on "write … up as a PDF document" and names the skill; body: the editorial rules; write one HTML file with `style.css` inlined; slug rule with the example from Review Focus 4; where the file goes (chat file / `~/Downloads/`, no overwrite); render with `render.sh` (path relative to the skill folder), exit 3 → reportlab; check: page count > 0 and look at an image of page 1 (`sips` on macOS, `pdftoppm` or `pypdfium2` in the sandbox), fix and re-render if text is cut off or glyphs are missing; then hand over the file and say where it is.

- [ ] **Step 7: Add the marketplace entry and validate**

Run: `claude plugin validate . && claude plugin validate claude-code/write-skills`
Expected: both pass.

- [ ] **Step 8: Commit** — `git add claude-code/write-skills .claude-plugin/marketplace.json`, subject "write-pdf skill: a PDF from a reply, printed from HTML", with a body.

### Task 2: `write-md`

**Files:**
- Create: `claude-code/write-skills/skills/write-md/SKILL.md`

**Interfaces:**
- Consumes: the plugin from Task 1 (no change to `plugin.json`; skills are found by folder).

- [ ] **Step 1: Write `SKILL.md`**: frontmatter `name: write-md`, description triggering on "write … down as a markdown (.md) file"; body: the editorial rules; `# Title` as the first line, no front matter; slug rule and example; where the file goes, no overwrite.

- [ ] **Step 2: Validate**

Run: `claude plugin validate claude-code/write-skills`
Expected: passes; the output lists both skills (or `ls claude-code/write-skills/skills` shows both).

- [ ] **Step 3: Commit** — subject "write-md skill: a markdown file from a reply", with a body.

### Task 3: Buttons name the skills; README

**Files:**
- Modify: `extension/content.js:177-186` (`ASK.md`, `ASK.pdf` and the comment above)
- Modify: `extension/manifest.json` (version bump, minor)
- Modify: `README.md` (Reply buttons table rows for ✎ .md / ✎ .pdf; *How the reply buttons work*; a new Install step 7; *Files*)

**Interfaces:**
- Consumes: skill names `write-md`, `write-pdf`.

- [ ] **Step 1: Change the prompts**: `ASK.md` = `Use the write-md skill to write ${reply} down as a markdown (.md) file.`; `ASK.pdf` = `Use the write-pdf skill to write ${reply} up as a PDF document. ` + today's remaining sentence unchanged. The comment says the skill is named in plain words (no slash command) so it matches in chats and falls back to a plain request without it.

- [ ] **Step 2: Check the script**

Run: `node --check extension/content.js && node -e "$(sed -n '/const ASK = {/,/^  };/p' extension/content.js); console.log(ASK.pdf('your last reply')); console.log(ASK.md('your last reply'))"`
Expected: both lines print, each starting "Use the write-… skill to".

- [ ] **Step 3: README**: what the skills do; Install step 7 — Claude Code: `/plugin install write-skills --marketplace wkusnierczyk/chrome-claude-extras`; claude.ai chats: zip `claude-code/write-skills/skills/write-pdf` (and `write-md`) and upload under Settings → Capabilities → Skills; the buttons work without them. Add the plugin to *Files*.

- [ ] **Step 4: Commit** — subject "Write buttons: name the write-md and write-pdf skills", with a body.

### Live checks (owner, after install; recorded on the PR)

- ✎ .pdf in a regular chat with `write-pdf` uploaded: a PDF with page numbers comes back, and Claude says it used the skill.
- ✎ .pdf in a Code session: the PDF lands in `~/Downloads/`.
- Whether the uploaded skill appears in a Code session without the plugin (`~/.claude/skills/synced/`).
- ✎ .pdf without the skill: still produces a PDF.
