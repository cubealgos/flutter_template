// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity

import 'dart:convert';

import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/atom_feed.dart';
import 'package:blog/src/emit/robots.dart';
import 'package:blog/src/emit/share_card.dart';
import 'package:blog/src/emit/sitemap.dart';
import 'package:blog/src/emit/xml_text.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/structured_data.dart';
import 'package:blog/src/site_config.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'support.dart';

PostLibrary fixture() => PostLibrary.fromPosts([
  parsePost(
    postSource(
      slug: 'en-one',
      extra: 'translation: k\nupdated: 2026-12-05\n',
      description: 'Fish & <chips> "quoted"',
    ),
  ),
  parsePost(
    postSource(slug: 'de-eins', lang: 'de', extra: 'translation: k\n'),
    folder: BlogLocale.de,
  ),
  parsePost(postSource(slug: 'alone', date: '2026-11-01')),
]);

const String _tokens = '''
:root {
  --color-bg: #f5f6fa;
  --color-bg-subtle: #e7ebf3;
  --color-surface: #ffffff;
  --color-fg: #12151c;
  --color-muted: #5b6478;
  --color-accent: #3b4fe0;
  --cut-md: 8px;
}
@media (prefers-color-scheme: dark) { :root { --color-bg: #0b0e14; } }
''';

void main() {
  final library = fixture();

  group('sitemap', () {
    final doc = XmlDocument.parse(sitemapXml(library));
    final urls = doc.findAllElements('url').toList();

    String loc(XmlElement url) => url.getElement('loc')!.innerText;

    test('lists the home page and every post, and no 404', () {
      expect(urls.map(loc), [
        'https://blog.example.com/',
        'https://blog.example.com/en-one/',
        'https://blog.example.com/alone/',
        'https://blog.example.com/de/',
        'https://blog.example.com/de/de-eins/',
      ]);
    });

    test('a translated post names both languages and x-default', () {
      final url = urls.firstWhere((u) => loc(u).endsWith('/en-one/'));
      final links = {
        for (final l in url.findElements('xhtml:link'))
          l.getAttribute('hreflang')!: l.getAttribute('href'),
      };

      expect(links, {
        'en': 'https://blog.example.com/en-one/',
        'de': 'https://blog.example.com/de/de-eins/',
        'x-default': 'https://blog.example.com/en-one/',
      });
    });

    test('an untranslated post names only itself, as its own x-default', () {
      final url = urls.firstWhere((u) => loc(u).endsWith('/alone/'));

      expect(url.findElements('xhtml:link'), hasLength(2));
    });

    test('x-default of a German page is the English one', () {
      final url = urls.firstWhere((u) => loc(u).endsWith('/de-eins/'));
      final xDefault = url
          .findElements('xhtml:link')
          .firstWhere((l) => l.getAttribute('hreflang') == 'x-default');

      expect(xDefault.getAttribute('href'), 'https://blog.example.com/en-one/');
    });

    test('lastmod: updated, else date; a home page takes the newest', () {
      String? lastmod(String end) => urls
          .firstWhere((u) => loc(u).endsWith(end))
          .getElement('lastmod')
          ?.innerText;

      expect(lastmod('/en-one/'), '2026-12-05');
      expect(lastmod('/alone/'), '2026-11-01');
      expect(lastmod('https://blog.example.com/'), '2026-12-05');
    });
  });

  test('robots.txt allows everything and names the sitemap', () {
    expect(robotsTxt(), contains('Allow: /'));
    expect(
      robotsTxt(),
      contains('Sitemap: https://blog.example.com/sitemap.xml'),
    );
  });

  group('atom feed', () {
    test('is well-formed, one entry per post of the language, escaped', () {
      final doc = XmlDocument.parse(atomFeedXml(library, BlogLocale.en));
      final feed = doc.rootElement;
      final entries = feed.findElements('entry').toList();

      expect(feed.getAttribute('xml:lang'), 'en');
      expect(entries.map((e) => e.getElement('id')!.innerText), [
        'https://blog.example.com/en-one/',
        'https://blog.example.com/alone/',
      ]);
      expect(
        entries.first.getElement('summary')!.innerText,
        'Fish & <chips> "quoted"',
      );
      expect(
        entries.first.getElement('updated')!.innerText,
        '2026-12-05T00:00:00Z',
      );
      expect(feed.getElement('updated')!.innerText, '2026-12-05T00:00:00Z');
    });

    test('the other language has its own feed address and entries', () {
      final feed = XmlDocument.parse(atomFeedXml(library, BlogLocale.de))
          .rootElement;

      expect(
        feed
            .findElements('link')
            .firstWhere((l) => l.getAttribute('rel') == 'self')
            .getAttribute('href'),
        'https://blog.example.com/de/feed.xml',
      );
      expect(feed.findElements('entry'), hasLength(1));
    });
  });

  test('xmlEscape escapes the four characters', () {
    expect(xmlEscape('a&b<c>"d'), 'a&amp;b&lt;c&gt;&quot;d');
  });

  group('share card', () {
    final theme = ShareCardTheme.fromTokensCss(_tokens);

    test('reads the light block of the token file', () {
      expect(theme.background, '#f5f6fa');
      expect(theme.band, '#e7ebf3');
      expect(theme.cut, 8);
    });

    test('a missing token is named', () {
      expect(
        () => ShareCardTheme.fromTokensCss(':root{}'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('--color-bg'),
          ),
        ),
      );
    });

    test('is a well-formed SVG carrying title and description, escaped', () {
      final post = library.bySlug(BlogLocale.en, 'en-one')!;
      final doc = XmlDocument.parse(shareCardSvg(post, theme));

      expect(doc.rootElement.getAttribute('width'), '1200');
      expect(doc.rootElement.getAttribute('height'), '630');
      expect(doc.innerText, contains('Fish & <chips> "quoted"'));
      expect(doc.innerText, contains('A title'));
      expect(doc.innerText, contains(productName));
    });

    test('the home card carries the site title', () {
      final doc = XmlDocument.parse(siteCardSvg(BlogLocale.de, theme));

      expect(doc.rootElement.getAttribute('lang'), 'de');
      expect(doc.innerText, contains('Kurz gesagt'));
    });

    test('wrapText breaks at spaces and ends in an ellipsis when cut', () {
      expect(wrapText('aa bb cc dd', 5, 5), ['aa bb', 'cc dd']);
      expect(wrapText('aa bb cc dd', 5, 1), ['aa bb…']);
      expect(wrapText('', 5, 2), isEmpty);
    });
  });

  group('structured data', () {
    Map<String, Object?> graphOf(PageMeta page) {
      final json = structuredDataJson(page, library)!;
      expect(json, isNot(contains('<')));

      return jsonDecode(json) as Map<String, Object?>;
    }

    test('a post: BlogPosting and a two-step BreadcrumbList', () {
      final post = library.bySlug(BlogLocale.en, 'en-one')!;
      final graph = (graphOf(PageMeta.post(post, library))['@graph']! as List)
          .cast<Map<String, Object?>>();
      final posting = graph.firstWhere((n) => n['@type'] == 'BlogPosting');
      final crumbs = graph.firstWhere((n) => n['@type'] == 'BreadcrumbList');

      expect(posting['headline'], 'A title');
      expect(posting['datePublished'], '2026-12-01');
      expect(posting['dateModified'], '2026-12-05');
      expect(posting['inLanguage'], 'en');
      expect(posting['image'], [
        {
          '@type': 'ImageObject',
          'url': 'https://blog.example.com/og/en/en-one.png',
          'width': 1200,
          'height': 630,
          'caption': 'Share card: A title · Your Product',
        },
      ]);
      expect(crumbs['itemListElement']! as List, hasLength(2));
    });

    test('a home page: Blog listing its posts and a one-step breadcrumb', () {
      final graph = (graphOf(PageMeta.home(BlogLocale.en))['@graph']! as List)
          .cast<Map<String, Object?>>();
      final blog = graph.firstWhere((n) => n['@type'] == 'Blog');

      expect(blog['blogPost']! as List, hasLength(2));
      expect(graph.last['itemListElement']! as List, hasLength(1));
    });

    test('a 404 has none; < is escaped so the block cannot close itself', () {
      expect(
        structuredDataJson(PageMeta.notFound(BlogLocale.en), library),
        isNull,
      );
      final post = library.bySlug(BlogLocale.en, 'en-one')!;

      expect(
        structuredDataJson(PageMeta.post(post, library), library),
        contains(r'\u003cchips>'),
      );
    });
  });
}
