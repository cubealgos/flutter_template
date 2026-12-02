---
title: How does the blog check a post before it builds?
description: Every post is read by a small parser that allows a short list of elements and fails the build with the file and line when it meets anything else.
slug: how-a-post-is-checked
lang: en
date: 2026-12-01
updated: 2026-12-02
translation: post-checks
next: how-the-theme-reads-tokens
sources:
  - title: Jaspr documentation
    url: https://docs.jaspr.site/
    note: how a static site is pre-rendered, which is the step that reads the posts
  - title: YAML 1.2 specification
    url: https://yaml.org/spec/1.2.2/
    note: the format of the front matter at the top of each file
---

<!-- A comment renders nothing. It may sit on its own lines or inside a paragraph. -->

The build reads every file under `content/<language>/` twice. First the front matter, then the body. A post that breaks a rule stops the build, so a mistake never reaches a reader.

## What the front matter must say

Five fields are required: `title`, `description`, `slug`, `lang` and `date`. Four are optional: `updated`, `translation`, `next` and `sources`. The description may be at most **155 characters**, the length a search result shows before it cuts the line.

Any other field fails the build, unless the blog's configuration lists it as one to ignore. That list lets a clone keep its own fields in the same files.

## What the body may contain

The body is a small subset of Markdown. It allows these elements and nothing else:

- `##` headings, the entries of the contents list;
- paragraphs, with `inline code`, **bold** text and [links](https://example.com/);
- lists made of lines that start with `- `;
- fenced code blocks.

A table, an image, a quote, a numbered list or raw HTML fails the build. The message names the file and the line:

```text
en/how-a-post-is-checked.md:12: link "http://example.com/a-very-long-address/that/keeps/going" must be https:, mailto:, an anchor or a site path
```

## Why a failed build is the right place

A reader cannot fix a broken post, and a search engine remembers one for weeks. The author can fix it in seconds, and only at build time is there an author to tell. The rest of the site is plain HTML, so nothing can go wrong later.
