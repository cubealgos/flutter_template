---
title: Page title for search engines, with the long wording a results page can show
description: A post may carry a long front-matter title for search and open with a short question as its own heading, which readers see instead.
slug: long-title-short-question
lang: en
date: 2026-11-30
translation: long-title
next: how-a-post-is-checked
sources:
  - title: Jaspr documentation
    url: https://docs.jaspr.site/
---

# Can a post have a long title and a short question?

Yes. The front-matter `title` is the document title and the title in the metadata: the browser tab, Open Graph, the feed and the structured data. The first line of the body may be one `# ` heading; readers see it as the page's only `h1`, in post lists, in the "next" box and on the share card.

## Without the heading

A post whose body starts at `##` shows its `title` everywhere, as before.

## Where the heading may stand

Only as the first line of the body, and only once. A `# ` heading anywhere else fails the build with the file and line.

## Example

```markdown
---
title: A long search title with the wording a results page can show, far longer than the short question below it

---

# The short question?
```

- The **first line** of the body is the `# ` heading.
- Read more in the [Jaspr documentation](https://docs.jaspr.site/).
