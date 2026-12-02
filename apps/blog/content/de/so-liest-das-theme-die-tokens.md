---
title: Wie liest das Theme die Design-Tokens?
description: Das Layout-Stylesheet kennt nur semantische Namen wie Seitengrund und Linkfarbe. Eine Theme-Datei bildet jeden Namen auf ein erzeugtes Design-Token ab.
slug: so-liest-das-theme-die-tokens
lang: de
date: 2026-11-24
translation: theme-tokens
next: so-wird-ein-beitrag-geprueft
sources:
  - title: Format der Design Tokens Community Group
    url: https://www.designtokens.org/tr/drafts/format/
    note: das Dateiformat, dem die Token-Dateien folgen
  - title: prefers-color-scheme auf MDN
    url: https://developer.mozilla.org/de/docs/Web/CSS/@media/prefers-color-scheme
    note: die Media Query, die die Farben zwischen hell und dunkel umschaltet
---

Der Blog hat drei Stylesheets, und nur eines davon wird von Hand bearbeitet, wenn ein Klon sein Aussehen ändert.

## Drei Dateien, drei Aufgaben

`tokens.g.css` wird aus den Token-Dateien unter `core/design/ui/tokens` erzeugt. Es enthält jede Farbe, Größe und Schrift als Custom Property und schaltet die Farben für den Dunkelmodus um. Niemand bearbeitet es.

`theme.css` bildet die Namen, die das Layout benutzt, auf diese Tokens ab. `blog.css` ist das Layout selbst und liest **nur** die semantischen Namen. Ein Token erwähnt es nie. Die Token-Dateien folgen dem [Design-Tokens-Format](https://www.designtokens.org/).

## Wie die Abbildung aussieht

Jede Zeile der Theme-Datei zeigt einen semantischen Namen auf ein Token:

```css
--bg: var(--color-bg); --band: var(--color-bg-subtle); --surface: var(--color-surface); --link: var(--color-link); --cut: var(--cut-md);
```

Um eine Farbe zu ändern, bearbeiten Sie die Token-Datei und führen `melos run gen` aus. Um einen Namen umzuhängen, ändern Sie eine Zeile in `theme.css`. In beiden Fällen bleibt das Layout, wie es ist.

## Warum das Band nie die Linkfarbe nutzt

Die Linkfarbe wird nur gegen den Seitengrund und die angehobene Fläche geprüft. Auf dem Band hinter dem Titel kann sie unter die Kontrastgrenze fallen. Darum nutzt Text auf dem Band, Links eingeschlossen, die Textfarbe.

- Seitengrund und Fläche werden gegen die Linkfarbe geprüft.
- Das Band wird nur gegen die Textfarbe und die gedämpfte Farbe geprüft.
