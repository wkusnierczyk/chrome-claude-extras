# Write skills: back the .md and .pdf buttons with Claude skills (#9)

## Intent

The ✎ .md and ✎ .pdf buttons each send one fixed sentence, so how the file is made is improvised
on every run, and changing it means changing the extension. A Claude skill holds that recipe
instead: the buttons stay the trigger, the skill decides how the file is written and built.

There is no specific complaint about today's output. The aim is consistent, clear, readable files
and a recipe that can change without an extension release.

## Goals

- Two skills, `write-md` and `write-pdf`, one per button.
- Work in regular claude.ai chats (the main use of ✎ .pdf) and in Code sessions.
- Nothing to install on the owner's Mac.
- The buttons keep working when the skills are not installed.

## Non-goals

- A house style: no header with project and date, no fixed font set. Clean and readable is enough.
- Changing the ⤓ .md download button; it stays in the browser with no Claude turn.

## Approaches

1. **HTML with a short stylesheet, printed to PDF** (picked). Claude writes the document as HTML,
   then prints it with weasyprint (present in the chat sandbox) or headless Chrome (the only PDF
   tool on the owner's Mac), reportlab as a last resort. One look in both places, nothing to
   install.
2. Leave rendering to Anthropic's built-in PDF skill (reportlab). Shortest skill, but on the Mac it
   needs `pip install reportlab`, and the look drifts.
3. Markdown through pandoc. Clean, but pandoc is on neither the Mac nor reliably in the sandbox.

## Design

### Editorial rules (both skills)

From today's prompts: a title and sections; drop conversational asides and references to earlier
messages; keep the reply's content and conclusions.

### `write-pdf`

- Write the document as one HTML file with a short embedded stylesheet: A4, comfortable margins,
  readable body text, page numbers at the foot of each page (CSS `@page` margin boxes, which
  weasyprint and Chrome 131+ both support).
- Render with the first that works: weasyprint; headless Chrome
  (`--headless --no-pdf-header-footer --print-to-pdf`); reportlab.
- Check before sending: the page count, and an image of the first page, looked at.
- Name the file after the title (a slug).

### `write-md`

- A `# Title` heading, no front matter, the file named after the title (a slug).

### Where files land

In a chat, as a file in the chat. In a Code session, `~/Downloads/` on the owner's Mac, not the
repository.

### Packaging

A second plugin in the existing marketplace, beside `decide-pane`:
`claude-code/write-skills/` with `skills/write-md/SKILL.md` and `skills/write-pdf/SKILL.md`
(the design discussion said `skills/` at the root; the plugin folder follows the repository's
layout instead). For chats, the README says how to zip a skill folder and upload it in settings.

### Buttons

The prompt names the skill in plain words, then keeps today's sentence as the fallback, e.g.
"Use the write-pdf skill to write your last reply up as a PDF document. …".

### README

What the skills do, installing them for Claude Code (the plugin) and claude.ai chats (upload), and
that the buttons work without them.

## Left to check live

- Whether a skill uploaded to claude.ai reaches Code sessions through `~/.claude/skills/synced/`.
- Chrome's rendering of the stylesheet next to weasyprint's.
