import 'package:blog/src/components/seo_head.dart';
import 'package:blog/src/components/site_footer.dart';
import 'package:blog/src/components/site_header.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The chrome every page shares: the head, a skip link (the first focusable
/// element), the header, `<main id="main-content">` around [content] and the
/// footer.
class PageFrame extends StatelessComponent {
  /// Wraps [content] in the chrome of the page described by [page].
  const PageFrame({
    required this.page,
    required this.library,
    required this.content,
    super.key,
  });

  /// The page's address, translations and texts.
  final PageMeta page;

  /// Every post, passed on to the head.
  final PostLibrary library;

  /// The page's own content, inside `<main>`.
  final List<Component> content;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(page.locale);

    return Component.fragment([
      SeoHead(page: page, library: library),
      a(href: '#main-content', classes: 'skip', [
        Component.text(strings.skipToContent),
      ]),
      SiteHeader(page: page),
      Component.element(tag: 'main', id: 'main-content', children: content),
      SiteFooter(page: page),
    ]);
  }
}
