---
title: How does the theme read the design tokens?
description: The layout stylesheet knows only semantic names such as the page ground and the link colour. One theme file maps each name onto a generated design token.
slug: how-the-theme-reads-tokens
lang: en
date: 2026-11-24
translation: theme-tokens
next: how-a-post-is-checked
sources:
  - title: Design Tokens Community Group format
    url: https://www.designtokens.org/tr/drafts/format/
    note: the file format the token files follow
  - title: prefers-color-scheme on MDN
    url: https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-color-scheme
    note: the media query that switches the colours between light and dark
---

The blog has three stylesheets, and only one of them is ever edited by hand when a clone changes its look.

## Three files, three jobs

`tokens.g.css` is generated from the token files under `core/design/ui/tokens`. It holds every colour, size and font as a custom property, and it switches the colours for dark mode. Nobody edits it.

`theme.css` maps the names the layout uses onto those tokens. `blog.css` is the layout itself and reads **only** the semantic names. It never mentions a token. The token files follow the [Design Tokens format](https://www.designtokens.org/).

## What the mapping looks like

Each line of the theme file points one semantic name at one token:

```css
--bg: var(--color-bg); --band: var(--color-bg-subtle); --surface: var(--color-surface); --link: var(--color-link); --cut: var(--cut-md);
```

To change a colour, edit the token file and run `melos run gen`. To re-point a name, change one line of `theme.css`. In both cases the layout stays as it is.

## Why the band never uses the link colour

A link colour is only checked against the page ground and the raised surface. On the band behind the title it can fall below the contrast limit. So text on the band, links included, uses the text colour.

- The page ground and the surface are checked against the link colour.
- The band is checked against the text colour and the muted colour only.
