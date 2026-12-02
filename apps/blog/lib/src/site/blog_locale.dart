import 'package:blog/src/site_config.dart';

/// A language the blog's words exist in. Which of them the site actually
/// serves is `siteLanguages` in `site_config.dart`.
///
/// Pure Dart, so the content layer and `tool/emit_static.dart` can use it
/// without Jaspr.
enum BlogLocale {
  /// English.
  en('en', 'en_US', 'English', 'EN'),

  /// German.
  de('de', 'de_DE', 'Deutsch', 'DE');

  BlogLocale(this.code, this.openGraphCode, this.nativeName, this.short);

  /// The `lang` and `hreflang` code.
  final String code;

  /// The `og:locale` value.
  final String openGraphCode;

  /// The language's own name, the text of its switch link.
  final String nativeName;

  /// The short form of [nativeName] the header shows on a phone.
  final String short;

  /// Whether this is the site's default language, served unprefixed.
  bool get isDefault => this == siteLanguages.first;

  /// The route prefix: empty for the default language, `/<code>` otherwise.
  String get pathPrefix => isDefault ? '' : '/$code';

  /// The other configured languages, the targets of the language switch.
  List<BlogLocale> get others => [
    for (final each in siteLanguages)
      if (each != this) each,
  ];

  /// The locale whose [code] is [code], or `null`.
  static BlogLocale? fromCode(String code) {
    for (final locale in BlogLocale.values) {
      if (locale.code == code) return locale;
    }

    return null;
  }
}
