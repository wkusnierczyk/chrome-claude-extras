---
name: write-md
description: Write a chat reply down as a markdown (.md) file that reads on its own, named after its title. Use when asked to use the write-md skill, or to write a reply (or other content) down as a markdown or .md file.
---

# write-md

Turn a reply into a markdown document someone reads on its own, and save it as a file.

## 1. Write the document

- Give it a title that says what the document is about (not "Your reply" or "Summary").
- Organise it into sections with `##` headings where the reply has more than one part; short
  replies may need only the title and a few paragraphs.
- Drop conversational asides ("Sure!", "Let me know if…", offers of further help) and references
  to earlier messages ("as I said above", "your last question").
- Keep the content and the conclusions: do not add claims, and do not drop facts, numbers, caveats,
  code or links.

## 2. Format

- The first line is `# <title>`. No front matter.
- Standard markdown: fenced code blocks with a language, pipe tables, inline links.

## 3. Name it and choose where it goes

- File name: the title as an ASCII slug: lower case, letters and digits, words joined by `-`,
  at most 60 characters, cut at a word boundary. Transliterate letters with diacritics
  (ł → l, ß → ss, ø → o) and drop other characters. Example:
  `Zażółć gęślą jaźń: notes!` → `zazolc-gesla-jazn-notes.md`.
- In a claude.ai chat: the folder whose files are shown to the user as downloads
  (`/mnt/user-data/outputs/`).
- In Claude Code (a terminal, or a Code session on claude.ai/code): `~/Downloads/`. Never the
  repository or working directory.
- Never overwrite: if the name is taken, add `-2`, `-3`, … before `.md`.

## 4. Hand it over

In a chat, present the file. In Claude Code, give its full path. Say in one line what the document
contains; do not repeat its text in the reply.
