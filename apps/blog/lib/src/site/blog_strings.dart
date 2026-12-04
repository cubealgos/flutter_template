// The fields are documented in reading order, next to the derived members
// that use them.
// ignore_for_file: solid_lints/member_ordering
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/format.dart';
import 'package:blog/src/site_config.dart';
import 'package:legal_facts/legal_facts.dart';

/// Every word of the page furniture, per language: the labels around a post,
/// not the posts themselves. A clone edits the text here (and the footer
/// slots), never inside a component. A slot that is `null` or empty is left
/// out of the page.
class BlogStrings {
  const BlogStrings._({
    required this.skipToContent,
    required this.brandSection,
    required this.mainNavLabel,
    required this.mainSiteShort,
    required this.languageNavLabel,
    required this.inShort,
    required this.shareCardAlt,
    required this.contentsLabel,
    required this.sourcesHeading,
    required this.nextPostHeading,
    required this.morePostsHeading,
    required this.homeDescription,
    required this.notFoundHeading,
    required this.notFoundText,
    required this.notFoundHome,
    required this.footerNavLabel,
    required this.feedLinkLabel,
    required this.footerDescriptor,
    required this.footerBottomLine,
    required this.footerStatement,
    required this.footerNotes,
    required this.postCount,
    required this.sectionCount,
    required this.readingTime,
    required this.updatedTemplate,
    required this.homeTitleTemplate,
  });

  /// The strings of [locale].
  static BlogStrings of(BlogLocale locale) => switch (locale) {
    BlogLocale.en => _en,
    BlogLocale.de => _de,
  };

  /// The skip link at the top of every page.
  final String skipToContent;

  /// The word after the brand in the header: "Blog".
  final String brandSection;

  /// The accessible name of the header navigation.
  final String mainNavLabel;

  /// The short text of the main-site link the header shows on a phone.
  final String mainSiteShort;

  /// The accessible name of the language switch.
  final String languageNavLabel;

  /// The label of the answer box under a post's title.
  final String inShort;

  /// The words before the card's text in its alternative text: "Share card".
  final String shareCardAlt;

  /// The label of the contents list.
  final String contentsLabel;

  /// The heading above a post's sources.
  final String sourcesHeading;

  /// The heading of the box that points at the next post.
  final String nextPostHeading;

  /// The heading above the list of further posts.
  final String morePostsHeading;

  /// The meta description of the home page and the subtitle of the feed.
  final String homeDescription;

  /// The 404 page's heading.
  final String notFoundHeading;

  /// The 404 page's text.
  final String notFoundText;

  /// The 404 page's link back to the home page.
  final String notFoundHome;

  /// The accessible name of the footer's link list.
  final String footerNavLabel;

  /// The text of the footer's link to the Atom feed.
  final String feedLinkLabel;

  /// The footer's descriptor: who runs the blog, in one line.
  final String? footerDescriptor;

  /// The footer's bottom line.
  final String? footerBottomLine;

  /// The footer's statement slot: one sentence set above the rest, or `null`.
  final String? footerStatement;

  /// The footer's notes slot: short paragraphs, none by default.
  final List<String> footerNotes;

  /// The template of the home page's title; `{name}` is the product name.
  final String homeTitleTemplate;

  /// "5 posts": the count of posts, in the language's plural form.
  final String Function(int) postCount;

  /// "7 sections": the count of contents entries.
  final String Function(int) sectionCount;

  /// "7 min read": the reading time of a post, in minutes.
  final String Function(int) readingTime;

  /// The "updated" note of a post; `{date}` is the formatted date.
  final String updatedTemplate;

  /// The label above the newest post on the home page: "Blog · 5 posts".
  String homeLabel(int posts) => '$brandSection · ${postCount(posts)}';

  /// The summary of the closed contents list on a phone.
  String contentsSummary(int sections) =>
      '$contentsLabel · ${sectionCount(sections)}';

  /// The "updated" note of a post whose front matter has an `updated` date.
  String updatedOn(DateTime date, BlogLocale locale) =>
      updatedTemplate.replaceAll('{date}', formatDate(date, locale));

  /// The title of the home page.
  String get homeTitle => homeTitleTemplate.replaceAll('{name}', productName);

  /// The title of the feed.
  String get feedTitle => homeTitle;

  static final BlogStrings _en = BlogStrings._(
    skipToContent: 'Skip to content',
    brandSection: 'Blog',
    mainNavLabel: 'Main site and language',
    mainSiteShort: 'Main site',
    languageNavLabel: 'Language',
    inShort: 'In short',
    shareCardAlt: 'Share card',
    contentsLabel: 'Contents',
    sourcesHeading: 'Sources',
    nextPostHeading: 'Next post',
    morePostsHeading: 'More posts',
    homeDescription:
        'Short posts that answer one question each: the answer first, then '
        'how it works.',
    notFoundHeading: 'Page not found',
    notFoundText:
        'There is no page at this address. The link may be out of date or '
        'mistyped.',
    notFoundHome: 'Back to the home page',
    footerNavLabel: 'Footer',
    feedLinkLabel: 'Atom feed',
    footerDescriptor:
        'Placeholder: say in one line who runs this blog. Edit '
        'lib/src/site/blog_strings.dart.',
    footerBottomLine: '© ${LegalFacts.companyName}',
    footerStatement: null,
    footerNotes: const [],
    postCount: (n) => n == 1 ? '1 post' : '$n posts',
    sectionCount: (n) => n == 1 ? '1 section' : '$n sections',
    readingTime: (minutes) => '$minutes min read',
    updatedTemplate: 'Updated {date}',
    homeTitleTemplate: '{name} Blog',
  );

  static final BlogStrings _de = BlogStrings._(
    skipToContent: 'Zum Inhalt springen',
    brandSection: 'Blog',
    mainNavLabel: 'Hauptseite und Sprache',
    mainSiteShort: 'Hauptseite',
    languageNavLabel: 'Sprache',
    inShort: 'Kurz gesagt',
    shareCardAlt: 'Vorschaubild',
    contentsLabel: 'Inhalt',
    sourcesHeading: 'Quellen',
    nextPostHeading: 'Nächster Beitrag',
    morePostsHeading: 'Weitere Beiträge',
    homeDescription:
        'Kurze Beiträge zu je einer Frage: erst die Antwort, dann der Weg '
        'dorthin.',
    notFoundHeading: 'Seite nicht gefunden',
    notFoundText:
        'Unter dieser Adresse gibt es keine Seite. Der Link ist vielleicht '
        'veraltet oder falsch getippt.',
    notFoundHome: 'Zurück zur Startseite',
    footerNavLabel: 'Fußbereich',
    feedLinkLabel: 'Atom-Feed',
    footerDescriptor:
        'Platzhalter: Ein Satz dazu, wer diesen Blog betreibt. Text in '
        'lib/src/site/blog_strings.dart ändern.',
    footerBottomLine: '© ${LegalFacts.companyName}',
    footerStatement: null,
    footerNotes: const [],
    postCount: (n) => n == 1 ? '1 Beitrag' : '$n Beiträge',
    sectionCount: (n) => n == 1 ? '1 Abschnitt' : '$n Abschnitte',
    readingTime: (minutes) => '$minutes Min. Lesezeit',
    updatedTemplate: 'Aktualisiert am {date}',
    homeTitleTemplate: '{name} Blog',
  );
}
