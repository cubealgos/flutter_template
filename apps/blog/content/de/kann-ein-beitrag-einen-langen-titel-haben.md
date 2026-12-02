---
title: Seitentitel für Suchmaschinen, mit dem langen Wortlaut, den eine Ergebnisseite zeigen kann
description: Ein Beitrag darf im Kopf einen langen Titel für die Suche tragen und mit einer kurzen Frage als eigener Überschrift beginnen.
slug: langer-titel-kurze-frage
lang: de
date: 2026-11-30
translation: long-title
next: so-wird-ein-beitrag-geprueft
sources:
  - title: Jaspr-Dokumentation
    url: https://docs.jaspr.site/
---

# Kann ein Beitrag einen langen Titel und eine kurze Frage haben?

Ja. Der `title` im Kopf ist der Dokumenttitel und der Titel in den Metadaten: Browser-Tab, Open Graph, Feed und strukturierte Daten. Die erste Zeile des Textes darf eine einzige `# `-Überschrift sein; Lesende sehen sie als einziges `h1` der Seite, in Beitragslisten, im „Als Nächstes“-Kasten und auf der Teilen-Karte.

## Ohne die Überschrift

Ein Beitrag, dessen Text bei `##` beginnt, zeigt überall seinen `title`, wie bisher.

## Wo die Überschrift stehen darf

Nur als erste Zeile des Textes und nur einmal. Eine `# `-Überschrift an anderer Stelle bricht den Build mit Datei und Zeile ab.

## Beispiel

```markdown
---
title: Ein langer Suchtitel mit dem Wortlaut, den eine Ergebnisseite zeigen kann, viel länger als die kurze Frage darunter
---

# Die kurze Frage?
```

- Die **erste Zeile** des Textes ist die `# `-Überschrift.
- Mehr in der [Jaspr-Dokumentation](https://docs.jaspr.site/).
