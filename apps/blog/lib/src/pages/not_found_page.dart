import 'package:blog/src/components/page_frame.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The 404 page (`/404.html`, `/de/404.html`): not indexed, in the same
/// band-and-box form, with a way back.
class NotFoundPage extends StatelessComponent {
  /// Creates the 404 page of [locale].
  const NotFoundPage({required this.library, required this.locale, super.key});

  /// Every post, passed on to the head.
  final PostLibrary library;

  /// The page's language.
  final BlogLocale locale;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(locale);

    return PageFrame(
      page: PageMeta.notFound(locale),
      library: library,
      content: [
        div(classes: 'qband', [
          div(classes: 'wrap', [
            h1([Component.text(strings.notFoundHeading)]),
          ]),
        ]),
        div(classes: 'wrap', [
          div(classes: 'answer-row', [
            section(classes: 'answer', [
              p(classes: 'a', [Component.text(strings.notFoundText)]),
              p(classes: 'facts', [
                a(href: homePath(locale), [
                  Component.text(strings.notFoundHome),
                ]),
              ]),
            ]),
          ]),
        ]),
      ],
    );
  }
}
