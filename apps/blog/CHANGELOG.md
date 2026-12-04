# Changelog

All notable changes to `blog` are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); releases are tagged
`blog-vX.Y.Z` (see `docs/releasing.md`).

## [Unreleased]

### Fixed

- A paragraph line starting with a number and a full stop (`128.`) is paragraph text, not a numbered
  list that fails the build; a block starting with `N.` still fails with file and line.

### Added

- Every post and every language home gets a 1200 × 630 PNG share card beside the SVG, written by
  `blog:emit` (headless Chrome or Chromium from `CHROME` or `PATH`; the self-hosted fonts and the
  token colours; the title wraps and shrinks to fit, 12 long German words included). `og:image`,
  `twitter:image` and the JSON-LD `image` point at the PNG, with `og:image:type`/`width`/`height`/`alt`
  and `twitter:image:alt`; the JSON-LD image is an `ImageObject` with size and caption. Each card is
  measured in the browser first: a title or answer that does not fit fails the build, naming the post
  (`de/slug`) and the part. New string
  `shareCardAlt` in `blog_strings.dart`.
- A post body may open with one `# ` heading: it is the page's `h1`, the text in lists, the "next"
  box and the share card, while the front matter's `title` stays the `<title>`, Open Graph, feed and
  structured data title. A `# ` heading elsewhere, or a second one, fails the build with file and line.
- `translationFrontMatterField` (`site_config.dart`) names the front-matter field that pairs a post with
  its translations (default `translation`); a value used twice in one language fails the build.
- `printFrontMatterSources` (`site_config.dart`, default `true`): `false` leaves out the list printed from
  the front matter's `sources`, for posts with their own sources section in the body.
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
