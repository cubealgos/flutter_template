import 'package:blog/src/site/blog_locale.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A link to [target], the other language version of the current page, named
/// in the target language.
class LanguageLink extends StatelessComponent {
  /// Creates a link to [target] at [href].
  const LanguageLink({
    required this.target,
    required this.href,
    super.key,
    this.withShortForm = false,
  });

  /// The language the link leads to.
  final BlogLocale target;

  /// The address of that language's version of the page.
  final String href;

  /// Whether a phone-sized `DE`-style short form is rendered beside the full
  /// name (the header; the CSS shows one of the two).
  final bool withShortForm;

  @override
  Component build(BuildContext context) {
    return a(
      href: href,
      attributes: {'lang': target.code, 'hreflang': target.code},
      [
        if (withShortForm) ...[
          span(classes: 'host', [Component.text(target.nativeName)]),
          span(
            classes: 'short',
            attributes: const {'aria-hidden': 'true'},
            [Component.text(target.short)],
          ),
        ] else
          Component.text(target.nativeName),
      ],
    );
  }
}
