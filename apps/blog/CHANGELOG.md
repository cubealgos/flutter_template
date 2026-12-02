# Changelog

All notable changes to `blog` are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); releases are tagged
`blog-vX.Y.Z` (see `docs/releasing.md`).

## [Unreleased]

### Added

- A post body may open with one `# ` heading: it is the page's `h1`, the text in lists, the "next"
  box and the share card, while the front matter's `title` stays the `<title>`, Open Graph, feed and
  structured data title. A `# ` heading elsewhere, or a second one, fails the build with file and line.
- `translationFrontMatterField` (`site_config.dart`) names the front-matter field that pairs a post with
  its translations (default `translation`); a value used twice in one language fails the build.
- A sample post pair in the heading form (`long-title-short-question`).

- The template's static blog: a [Jaspr](https://jaspr.site) **static** site beside `apps/website`,
  built from Markdown posts (`content/<lang>/*.md`) with front matter and a strict body subset
  (`##` headings, paragraphs, `-` lists, fenced code, inline code, bold, links; an HTML comment
  renders nothing; anything else fails the build with the file and line).
- The "answer first" layout: a question band with the "In short" box overlapping its edge, a
  contents list (two columns on a wide screen, a closed `<details>` on a phone), a 66-character text
  column with wrapping code, sources, the next post and more posts; a home page in the same form;
  a 404 page; a footer of optional slots.
- One theme file (`web/theme.css`) mapping semantic properties onto the generated `web/tokens.g.css`
  (`melos run gen`, `gen:blog-tokens`); light and dark follow `prefers-color-scheme`.
- Per page: canonical address, meta description, Open Graph and Twitter tags, `hreflang`
  alternates with `x-default`, JSON-LD (`BlogPosting`/`Blog` and `BreadcrumbList`); per site
  `sitemap.xml`, `robots.txt`, one Atom feed per language and one SVG share card per post.
- `melos run blog:build`, `blog:serve` and `blog:emit`.
- Two placeholder posts, each in English and German.
