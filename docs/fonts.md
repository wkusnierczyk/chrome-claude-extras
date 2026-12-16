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

/* Code (inline and blocks): Noto Sans Mono SemiCondensed */
pre, pre *, code, code *, kbd, samp {
  font-family: "Noto Sans Mono", monospace !important;
  font-stretch: semi-condensed !important;
}
```

The change shows at once; open claude.ai tabs need no reload. A style on the domain applies to every chat and Code session on claude.ai, in every tab, and stays after Chrome restarts. It does not reach other Chrome profiles or computers unless you turn on sync in Stylus's options.

If the fonts change in one chat but not in another, the style is limited to one address: see step 3.

### How it works

- **`body *` reaches every element.** A rule on `body` alone is not enough: claude.ai sets fonts on inner elements, and those win over anything they inherit.
- **`pre *` and `code *` reach inside code blocks.** Syntax colouring wraps every word of a code block in an element of its own, each with its own font. A rule on `pre` and `code` alone leaves those words in claude.ai's font.
- **The code rule must come second.** Both rules carry `!important` and the same weight, so where they overlap (code is also inside `body`), the one further down wins.
- **Widths are styles, not families.** Font files name SemiCondensed, Condensed and the like as styles of Noto Sans Mono, so CSS names the family `"Noto Sans Mono"` and picks the width with `font-stretch`. The CSS values, narrowest to widest: `ultra-condensed`, `extra-condensed`, `condensed`, `semi-condensed`, `normal`, `semi-expanded`, `expanded`, and so on. A width the font does not have falls back to the nearest one it does.
- **The second name is the fallback.** `sans-serif` and `monospace` stand in when the font is not installed, so a missing font leaves the page readable rather than broken.

## 3. Check which font is used

Right-click some text, **Inspect**, then the **Computed** tab. At the bottom, **Rendered Fonts** names the font Chrome actually drew with, for example `Noto Sans Mono SemiCondensed`. If it names another font, the font is not installed under that name, or the selector missed the element.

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

claude.ai's markup can change. If the text or code goes back to claude.ai's font, inspect the element (section 3): the **Styles** tab shows which rule sets its font, and a selector added to the matching rule in the style takes it back.
