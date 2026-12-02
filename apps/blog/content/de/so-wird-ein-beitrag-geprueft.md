---
title: Wie prüft der Blog einen Beitrag, bevor er gebaut wird?
description: Ein kleiner Parser lässt nur eine kurze Liste von Elementen zu und bricht den Build mit Datei und Zeile ab, sobald im Beitrag etwas anderes steht.
slug: so-wird-ein-beitrag-geprueft
lang: de
date: 2026-12-01
updated: 2026-12-02
translation: post-checks
next: so-liest-das-theme-die-tokens
sources:
  - title: Jaspr-Dokumentation
    url: https://docs.jaspr.site/
    note: wie eine statische Seite vorab gerendert wird, also der Schritt, der die Beiträge liest
  - title: YAML-1.2-Spezifikation
    url: https://yaml.org/spec/1.2.2/
    note: das Format des Kopfbereichs am Anfang jeder Datei
---

<!-- Ein Kommentar wird nicht angezeigt. Er darf in eigenen Zeilen oder mitten in einem Absatz stehen. -->

Der Build liest jede Datei unter `content/<Sprache>/` zweimal. Zuerst den Kopfbereich, dann den Text. Ein Beitrag, der eine Regel verletzt, stoppt den Build, damit ein Fehler nie bei einer Leserin ankommt.

## Was der Kopfbereich sagen muss

Fünf Felder sind Pflicht: `title`, `description`, `slug`, `lang` und `date`. Vier sind freiwillig: `updated`, `translation`, `next` und `sources`. Die Beschreibung darf höchstens **155 Zeichen** lang sein, so viel zeigt ein Suchergebnis, bevor es die Zeile abschneidet.

Jedes andere Feld bricht den Build ab, außer die Konfiguration des Blogs führt es als zu ignorierend auf. Mit dieser Liste behält ein Klon eigene Felder in denselben Dateien.

## Was der Text enthalten darf

Der Text ist eine kleine Teilmenge von Markdown. Sie erlaubt diese Elemente und nichts sonst:

- `##`-Überschriften, die Einträge der Inhaltsliste;
- Absätze mit `Code im Text`, **fettem** Text und [Links](https://example.com/);
- Listen aus Zeilen, die mit `- ` beginnen;
- Codeblöcke in Zaunform.

Eine Tabelle, ein Bild, ein Zitat, eine nummerierte Liste oder rohes HTML bricht den Build ab. Die Meldung nennt Datei und Zeile:

```text
de/so-wird-ein-beitrag-geprueft.md:12: link "http://example.com/eine-sehr-lange-adresse/die/immer-weiter/geht" must be https:, mailto:, an anchor or a site path
```

## Warum ein fehlgeschlagener Build der richtige Ort ist

Eine Leserin kann einen kaputten Beitrag nicht reparieren, und eine Suchmaschine merkt sich ihn wochenlang. Der Autor repariert ihn in Sekunden, und nur beim Build gibt es einen Autor, dem man es sagen kann. Der Rest der Seite ist einfaches HTML, später kann also nichts mehr schiefgehen.
