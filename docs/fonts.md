# Your own fonts on claude.ai

claude.ai picks its own fonts, and Chrome has no per-site font setting: the fonts under `chrome://settings/fonts` apply only to pages that leave the choice to the browser, and claude.ai does not. A style extension can override it, with a few lines of CSS.

This guide uses Noto as the example: **Noto Sans** for the chat text and **Noto Sans Mono SemiCondensed** for code. Any installed font works the same way.

## 1. Install Stylus

[Stylus](https://chromewebstore.google.com/detail/stylus/clngdbkpkpeebahjckkjfobafhncgmne) applies your own CSS to the sites you choose. Check that the publisher is Stylus (openstyles), then **Add to Chrome**. Searching the store for "Stylus" may not find it; the link does.

## 2. Write the style

1. Open claude.ai.
2. Click the Stylus icon. Next to **Write style for:**, click **claude.ai**, the site's name, not the page's full address after it: clicking the address limits the style to that one page, such as a single chat or Code session.
3. Above the editor, check that the style applies to **URLs on the domain** `claude.ai`. If it says **URLs starting with** and a longer address, change it to **URLs on the domain** and `claude.ai`.
4. Paste the CSS and save.

```css
/* Text: Noto Sans */
html, body, body * {
  font-family: "Noto Sans", sans-serif !important;
  font-stretch: normal !important;
}

/* Inline code, and code outside the code-block component */
:is(pre, code, kbd, samp):not(#\#):not(#\#),
:is(pre, code):not(#\#):not(#\#) * {
  font-family: "Noto Sans Mono", monospace !important;
  font-stretch: semi-condensed !important;
}

/* Code blocks and diffs: drawn inside diffs-container's shadow root,
   which reads its font from these variables */
diffs-container:not(#\#):not(#\#) {
  --diffs-font-family: "Noto Sans Mono", monospace !important;
  --diffs-header-font-family: "Noto Sans Mono", monospace !important;
  font-stretch: semi-condensed !important;
}
```

`--diffs-header-font-family` sets the line above a code block that names the file. Leave it out to keep claude.ai's font there.

The change shows at once; open claude.ai tabs need no reload. A style on the domain applies to every chat and Code session on claude.ai, in every tab, and stays after Chrome restarts. It does not reach other Chrome profiles or computers unless you turn on sync in Stylus's options.

If the fonts change in one chat but not in another, the style is limited to one address: see step 3.

### How it works

- **`body *` reaches every element.** A rule on `body` alone is not enough: claude.ai sets fonts on inner elements, and those win over anything they inherit.
- **Code blocks live in a shadow root.** claude.ai draws code blocks and diffs with a `diffs-container` component, inside a shadow root: a sealed part of the page with styles of its own, which no outside selector reaches. Two things do pass through: inherited properties such as `font-stretch`, unless the component sets them itself, and CSS variables. The component takes its font from `var(--diffs-font-family, …)`, so setting that variable on `diffs-container` changes it.
- **`pre *` and `code *` reach inside code outside that component.** Syntax colouring wraps every word in an element of its own, each with its own font. A rule on `pre` and `code` alone would leave those words in claude.ai's font.
- **`:not(#\#)` adds weight.** Every rule here carries `!important`, so where two apply to the same element, the more specific one wins. Each `:not(#\#)` matches every element but counts as an ID selector, so the code rules win over the text rule's `body *` (which also matches `diffs-container`) and over claude.ai's own class-based rules.
- **Widths are styles, not families.** Font files name SemiCondensed, Condensed and the like as styles of Noto Sans Mono, so CSS names the family `"Noto Sans Mono"` and picks the width with `font-stretch`. The CSS values, narrowest to widest: `ultra-condensed`, `extra-condensed`, `condensed`, `semi-condensed`, `normal`, `semi-expanded`, `expanded`, and so on. A width the font does not have falls back to the nearest one it does.
- **The second name is the fallback.** `sans-serif` and `monospace` stand in when the font is not installed, so a missing font leaves the page readable rather than broken.

## 3. Check which font is used

On a message, claude.ai replaces Chrome's right-click menu with its own, so **Inspect** is not there. Press **Ctrl+Shift+C** (**Cmd+Shift+C** on macOS) and click the text instead: DevTools opens with that element selected. In the **Computed** tab, **Rendered Fonts** at the bottom names the font Chrome actually drew with, for example `Noto Sans Mono SemiCondensed`. If it names another font, the font is not installed under that name, or the style missed the element.

The element picker cannot select inside a shadow root from the page. For code blocks, use the snippets in [When it stops working](#when-it-stops-working).

## 4. Install a font the machine does not have

Chrome reads the fonts installed in the system. After installing one, **quit Chrome completely and start it again**: a running Chrome does not see new fonts.

First check whether it is there already.

- **Linux**: `fc-list : family style | grep -i "noto sans mono"`. Each line names a family and its styles, e.g. `Noto Sans Mono:style=SemiCondensed`.
- **macOS**: open **Font Book** and search for the name.

### Linux

From the distribution's packages, if it has the font (Noto in this example):

| Distribution | Command |
|---|---|
| Debian, Ubuntu, Kali | `sudo apt install fonts-noto` |
| Fedora | `sudo dnf install google-noto-sans-fonts google-noto-sans-mono-fonts` |
| Arch | `sudo pacman -S noto-fonts` |
| Gentoo | `sudo emerge media-fonts/noto` |

Or by hand, for any font and without root:

1. Download the font files (`.ttf` or `.otf`). For Noto: [fonts.google.com/noto](https://fonts.google.com/noto), the font's page, **Get font**, **Download all**.
2. Copy them into a folder of their own under `~/.local/share/fonts`, and refresh the font cache:

   ```sh
   mkdir -p ~/.local/share/fonts/NotoSansMono
   unzip -j -o ~/Downloads/Noto_Sans_Mono.zip 'static/*.ttf' -d ~/.local/share/fonts/NotoSansMono
   fc-cache -f ~/.local/share/fonts
   fc-list : family style | grep -i "noto sans mono"
   ```

### macOS

- **By hand**: download the font files as above, select them all and double-click; Font Book opens, then **Install**.
- **With Homebrew**: `brew install --cask font-noto-sans font-noto-sans-mono`. Homebrew's font casks are named `font-` plus the font's name, in lower case with hyphens.

### Variable and static files

Google Fonts zips carry two kinds of files. A **variable** font is a single file holding every weight and width. **Static** files, in the zip's `static/` folder, hold one style each, such as `NotoSansMono-SemiCondensed.ttf`. Chrome can use either, but if `font-stretch` makes no difference with the variable file, install the static ones instead.

## When it stops working

claude.ai's markup can change. If the text or code goes back to claude.ai's font, find out how the page draws it now.

For ordinary elements, pick one as in [section 3](#3-check-which-font-is-used): the **Styles** tab shows which rule sets its font, and a selector added to the matching rule in the style takes it back.

For code, run these in the Console: on a page with a code block, press **Ctrl+Shift+J** (**Cmd+Option+J** on macOS), paste, press Enter. The first time, Chrome asks you to type `allow pasting`. Both only read the page.

**Is the code in the page, or in a shadow root?**

```js
(() => {
  const el = document.querySelector('pre code span, pre code, pre');
  if (!el) return { pre: 'none in page', iframes: document.querySelectorAll('iframe').length,
    shadowHosts: [...document.querySelectorAll('*')].filter(e => e.shadowRoot).map(e => e.tagName) };
  const cs = getComputedStyle(el);
  const path = []; for (let p = el; p && p !== document.body; p = p.parentElement)
    path.push(p.tagName.toLowerCase() + (p.classList.length ? '.' + [...p.classList].join('.') : ''));
  return { family: cs.fontFamily, stretch: cs.fontStretch, inline: el.getAttribute('style'),
    inShadow: el.getRootNode() !== document, path: path.slice(0, 6) };
})()
```

A `path` means the code is an ordinary page element: a selector on one of the classes it lists reaches it. `pre: 'none in page'` with `shadowHosts` means it is inside shadow roots.

**What does a shadow root read its font from?**

```js
(() => [...document.querySelectorAll('*')].filter(e => e.shadowRoot).map(h => {
  const r = h.shadowRoot, t = r.querySelector('code, pre, span');
  const css = [...r.querySelectorAll('style')].map(s => s.textContent)
    .concat([...r.adoptedStyleSheets].map(s => [...s.cssRules].map(x => x.cssText).join('\n'))).join('\n');
  return { host: h.tagName.toLowerCase() + (h.classList.length ? '.' + [...h.classList].join('.') : ''),
    sample: t && t.tagName, family: t && getComputedStyle(t).fontFamily,
    fontRules: (css.match(/[^{};]*font-family[^;}]*/g) || []).slice(0, 5),
    vars: [...new Set(css.match(/--[\w-]*font[\w-]*/g) || [])] };
}))()
```

`host` names the element to put the rule on. `fontRules` shows how the shadow root sets its font: a `var(--…)` there names the variable to set on that host, as `--diffs-font-family` is set on `diffs-container` above. If its rules name fonts directly, with no variable, outside CSS cannot change them.
