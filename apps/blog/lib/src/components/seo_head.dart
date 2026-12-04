import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site/structured_data.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

/// The `<head>` of one page: title, description, canonical address, one
/// `hreflang` alternate per existing language version plus `x-default`, Open
/// Graph and Twitter tags, the Atom feed of the page's language, the
/// stylesheets, the icon and the structured data.
///
/// Rendered through `Document.head`/`Document.html`, which Jaspr hoists into
/// the real `<head>`/`<html>` wherever they are mounted. No script is loaded:
/// the blog reads without JavaScript. The only `<script>` is the JSON-LD
/// block, which is data a browser never runs.
class SeoHead extends StatelessComponent {
  /// Creates the head of the page described by [page].
  const SeoHead({required this.page, required this.library, super.key});

  /// The page's address, translations and texts.
  final PageMeta page;

  /// Every post, for the structured data of a home page.
  final PostLibrary library;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(page.locale);
    final json = structuredDataJson(page, library);

    return Component.fragment([
      Document.html(attributes: {'lang': page.locale.code}),
      Document.head(
        title: page.title,
        children: [
          meta(name: 'description', content: page.description),
          if (page.noIndex)
            const meta(name: 'robots', content: 'noindex, follow')
          else
            ..._alternates(),
          ..._social(),
          link(
            href: feedPath(page.locale),
            rel: 'alternate',
            type: 'application/atom+xml',
            attributes: {'title': strings.feedTitle},
          ),
          const link(href: '/tokens.g.css', rel: 'stylesheet'),
          const link(href: '/theme.css', rel: 'stylesheet'),
          const link(href: '/blog.css', rel: 'stylesheet'),
          const link(href: '/favicon.svg', rel: 'icon', type: 'image/svg+xml'),
          if (json != null)
            script(
              attributes: const {'type': 'application/ld+json'},
              content: json,
            ),
        ],
      ),
    ]);
  }

  List<Component> _alternates() => [
    link(href: page.canonicalUrl, rel: 'canonical'),
    for (final MapEntry(key: code, value: url) in page.alternateUrls.entries)
      link(href: url, rel: 'alternate', attributes: {'hreflang': code}),
    link(
      href: page.defaultUrl,
      rel: 'alternate',
      attributes: const {'hreflang': 'x-default'},
    ),
  ];

  /// The Open Graph image's type, size and alternative text.
  List<Component> _imageDetails() => [
    const meta(attributes: {'property': 'og:image:type'}, content: 'image/png'),
    const meta(
      attributes: {'property': 'og:image:width'},
      content: '$shareCardWidth',
    ),
    const meta(
      attributes: {'property': 'og:image:height'},
      content: '$shareCardHeight',
    ),
    meta(
      attributes: const {'property': 'og:image:alt'},
      content: page.imageAlt,
    ),
  ];

  List<Component> _social() {
    final post = page.post;
    final image = absoluteUrl(page.imagePath);
    final updated = post?.updated;

    return [
      meta(
        attributes: const {'property': 'og:type'},
        content: post == null ? 'website' : 'article',
      ),
      const meta(
        attributes: {'property': 'og:site_name'},
        content: productName,
      ),
      meta(
        attributes: const {'property': 'og:locale'},
        content: page.locale.openGraphCode,
      ),
      meta(attributes: const {'property': 'og:title'}, content: page.title),
      meta(
        attributes: const {'property': 'og:description'},
        content: page.description,
      ),
      meta(
        attributes: const {'property': 'og:url'},
        content: page.canonicalUrl,
      ),
      meta(attributes: const {'property': 'og:image'}, content: image),
      ..._imageDetails(),
      if (post != null)
        meta(
          attributes: const {'property': 'article:published_time'},
          content: post.isoDate,
        ),
      if (post != null && updated != null)
        meta(
          attributes: const {'property': 'article:modified_time'},
          content: post.isoModified,
        ),
      const meta(name: 'twitter:card', content: 'summary_large_image'),
      meta(name: 'twitter:title', content: page.title),
      meta(name: 'twitter:description', content: page.description),
      meta(name: 'twitter:image', content: image),
      meta(name: 'twitter:image:alt', content: page.imageAlt),
    ];
  }
}
