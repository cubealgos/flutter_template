import 'package:blog/src/content/post.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';

/// What the head of one page and the chrome around it need to know: the
/// page's own address, its translations and where the language links go.
///
/// The head links, the sitemap and the language switch all read this one
/// value, so they cannot disagree.
class PageMeta {
  /// Creates the metadata of a page.
  const PageMeta({
    required this.locale,
    required this.path,
    required this.title,
    required this.description,
    this.post,
    this.alternates = const {},
    this.noIndex = false,
    this.isHome = false,
  });

  /// The metadata of the home page of [locale]: every configured language's
  /// home is its alternate.
  factory PageMeta.home(BlogLocale locale) {
    final strings = BlogStrings.of(locale);

    return PageMeta(
      locale: locale,
      path: homePath(locale),
      title: strings.homeTitle,
      description: strings.homeDescription,
      alternates: {for (final each in siteLanguages) each: homePath(each)},
      isHome: true,
    );
  }

  /// The metadata of [post]'s page: its translations are its `hreflang`
  /// alternates and the targets of the language links.
  factory PageMeta.post(Post post, PostLibrary library) {
    return PageMeta(
      locale: post.locale,
      path: post.path,
      title: '${post.title} · $productName',
      description: post.description,
      alternates: {
        post.locale: post.path,
        for (final MapEntry(:key, :value)
            in library.translationsOf(post).entries)
          key: value.path,
      },
      post: post,
    );
  }

  /// The metadata of the 404 page of [locale]: not indexed, no alternates.
  factory PageMeta.notFound(BlogLocale locale) {
    final strings = BlogStrings.of(locale);

    return PageMeta(
      locale: locale,
      path: notFoundPath(locale),
      title: '${strings.notFoundHeading} · $productName',
      description: strings.notFoundText,
      noIndex: true,
    );
  }

  /// The page's language.
  final BlogLocale locale;

  /// The page's own path, with its trailing slash (`/de/foo/`), or the 404
  /// file's path.
  final String path;

  /// The text of `<title>`, `og:title` and `twitter:title`.
  final String title;

  /// The meta description.
  final String description;

  /// Every language version of this page that exists, by language, as a path;
  /// includes this page itself. Empty for the 404 pages.
  final Map<BlogLocale, String> alternates;

  /// The post this page shows, for a post page.
  final Post? post;

  /// Whether the page asks search engines to stay away (the 404 pages).
  final bool noIndex;

  /// Whether this is a language's home page.
  final bool isHome;

  /// The page's absolute canonical address.
  String get canonicalUrl => absoluteUrl(path);

  /// Every language version by language code, as an absolute address.
  Map<String, String> get alternateUrls => {
    for (final entry in alternates.entries)
      entry.key.code: absoluteUrl(entry.value),
  };

  /// The `x-default` alternate: the default language's version when it
  /// exists, otherwise the page itself.
  String get defaultUrl => absoluteUrl(alternates[siteLanguages.first] ?? path);

  /// The path of the page's share card, the PNG.
  String get imagePath {
    final post = this.post;

    return post == null
        ? siteCardPngPath(locale)
        : shareCardPngPath(post.locale, post.slug);
  }

  /// The alternative text of the share card: what it shows, the heading and
  /// the brand's name.
  String get imageAlt {
    final heading = post?.heading ?? BlogStrings.of(locale).homeTitle;

    return '${BlogStrings.of(locale).shareCardAlt}: $heading · $productName';
  }

  /// Where the language link to [target] goes: the translation of this page
  /// when there is one, otherwise that language's home page.
  String switchPath(BlogLocale target) =>
      alternates[target] ?? homePath(target);
}

/// Every page a search engine may index, for the sitemap: the home page of
/// every language and every post.
List<PageMeta> indexablePages(PostLibrary library) => [
  for (final locale in siteLanguages) ...[
    PageMeta.home(locale),
    for (final post in library.postsFor(locale)) PageMeta.post(post, library),
  ],
];
