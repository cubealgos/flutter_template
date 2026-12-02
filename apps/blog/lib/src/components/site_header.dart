import 'package:blog/src/components/language_link.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The host of [mainSiteUrl], the long text of the main-site link.
String get mainSiteHost => Uri.parse(mainSiteUrl).host;

/// The header: the brand and "Blog" on the left; the link to the main site
/// and the language switch on the right. On one row down to 360 px: under
/// 30 rem the host and the language name shorten to "Main site" and `DE`,
/// and the full names stay in the markup for screen readers.
class SiteHeader extends StatelessComponent {
  /// Creates the header of the page described by [page].
  const SiteHeader({required this.page, super.key});

  /// The page the header sits on.
  final PageMeta page;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(page.locale);

    return header(classes: 'site-head', [
      div(classes: 'wrap', [
        a(href: homePath(page.locale), classes: 'brand', [
          const span(classes: 'name', [Component.text(productName)]),
          span(classes: 'tag', [Component.text(strings.brandSection)]),
        ]),
        nav(
          classes: 'head-nav',
          attributes: {'aria-label': strings.mainNavLabel},
          [
            a(href: mainSiteUrl, classes: 'site-link', [
              span(classes: 'host', [Component.text(mainSiteHost)]),
              span(
                classes: 'short',
                attributes: const {'aria-hidden': 'true'},
                [Component.text(strings.mainSiteShort)],
              ),
            ]),
            for (final other in page.locale.others)
              LanguageLink(
                target: other,
                href: page.switchPath(other),
                withShortForm: true,
              ),
          ],
        ),
      ]),
    ]);
  }
}
