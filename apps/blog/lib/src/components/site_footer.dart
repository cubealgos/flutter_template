import 'package:blog/src/components/language_link.dart';
import 'package:blog/src/components/site_header.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The footer, built from optional slots: a statement, a descriptor, notes,
/// links and a bottom line. A slot whose text is `null` or empty in
/// `BlogStrings` is left out, so a clone fills what it needs. The links slot
/// always carries the main site, the Atom feed and the other languages.
class SiteFooter extends StatelessComponent {
  /// Creates the footer of the page described by [page].
  const SiteFooter({required this.page, super.key});

  /// The page the footer sits on.
  final PageMeta page;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(page.locale);
    final statement = strings.footerStatement;
    final descriptor = strings.footerDescriptor;
    final bottom = strings.footerBottomLine;
    final notes = strings.footerNotes.where((note) => note.isNotEmpty);

    return footer(classes: 'site-foot', [
      div(classes: 'wrap', [
        if (statement != null && statement.isNotEmpty)
          p(classes: 'foot-statement', [Component.text(statement)]),
        if (descriptor != null && descriptor.isNotEmpty)
          p(classes: 'foot-descriptor', [Component.text(descriptor)]),
        if (notes.isNotEmpty)
          div(classes: 'foot-notes', [
            for (final note in notes) p([Component.text(note)]),
          ]),
        nav(
          classes: 'foot-links',
          attributes: {'aria-label': strings.footerNavLabel},
          [
            a(href: mainSiteUrl, [Component.text(mainSiteHost)]),
            a(href: feedPath(page.locale), [
              Component.text(strings.feedLinkLabel),
            ]),
            for (final other in page.locale.others)
              LanguageLink(target: other, href: page.switchPath(other)),
          ],
        ),
        if (bottom != null && bottom.isNotEmpty)
          p(classes: 'foot-bottom', [Component.text(bottom)]),
      ]),
    ]);
  }
}
