import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site_config.dart';

/// Slugs a post may not use: the routes and static folders that live at the
/// same level (`/de/`, `/og/`, `/404.html`, ...), plus every language code.
final Set<String> reservedSlugs = {
  for (final locale in BlogLocale.values) locale.code,
  'og',
  'fonts',
  '404',
  'feed',
  'sitemap',
  'robots',
  'favicon',
  'tokens',
  'theme',
  'blog',
};

/// The path of a language's home page: `/` or `/de/`.
String homePath(BlogLocale locale) => '${locale.pathPrefix}/';

/// The path of the post [slug] in [locale].
String postPath(BlogLocale locale, String slug) =>
    '${locale.pathPrefix}/$slug/';

/// The path of the static-host 404 page of [locale].
String notFoundPath(BlogLocale locale) => '${locale.pathPrefix}/404.html';

/// The path of the Atom feed of [locale].
String feedPath(BlogLocale locale) => '${locale.pathPrefix}/feed.xml';

/// The path of the SVG share card of the post [slug] in [locale].
String shareCardPath(BlogLocale locale, String slug) =>
    '/og/${locale.code}/$slug.svg';

/// The path of the SVG share card of the home page of [locale].
String siteCardPath(BlogLocale locale) => '/og/${locale.code}/site.svg';

/// The path of the PNG share card of the post [slug] in [locale]: the one
/// the page metadata points at.
String shareCardPngPath(BlogLocale locale, String slug) =>
    '/og/${locale.code}/$slug.png';

/// The path of the PNG share card of the home page of [locale].
String siteCardPngPath(BlogLocale locale) => '/og/${locale.code}/site.png';

/// The width of a share card, in pixels (the Open Graph size).
const int shareCardWidth = 1200;

/// The height of a share card, in pixels.
const int shareCardHeight = 630;

/// The absolute address of [path] on this site.
String absoluteUrl(String path) => '$siteOrigin$path';

/// The request path Jaspr's static crawler is asked for, and sees in
/// `context.url`: [path] without its trailing slash (`/` stays `/`).
String routeKey(String path) => path.length > 1 && path.endsWith('/')
    ? path.substring(0, path.length - 1)
    : path;
