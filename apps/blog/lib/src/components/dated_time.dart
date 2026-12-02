import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/format.dart';
import 'package:jaspr/jaspr.dart';

/// A `<time datetime>` element showing [date] the way [locale] writes it.
///
/// `package:jaspr`'s `dom` set has no typed wrapper for `<time>`, so this uses
/// the same `Component.element` escape hatch `Document` itself is built on.
class DatedTime extends StatelessComponent {
  /// Creates the element.
  const DatedTime({required this.date, required this.locale, super.key});

  /// The date shown.
  final DateTime date;

  /// The language the date is written in.
  final BlogLocale locale;

  @override
  Component build(BuildContext context) {
    return Component.element(
      tag: 'time',
      attributes: {
        'datetime': date.toIso8601String().substring(0, _isoDateLength),
      },
      children: [Component.text(formatDate(date, locale))],
    );
  }
}

/// The length of `YYYY-MM-DD`.
const int _isoDateLength = 10;
