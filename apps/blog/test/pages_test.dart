// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity
// ignore_for_file: lines_longer_than_80_chars

import 'package:blog/app.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/pages/post_page.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/server.dart' show Jaspr;
import 'package:jaspr_test/server_test.dart';

const int _httpOk = 200;

void main() {
  // `ServerTester` never calls `main.server.dart`'s own initialisation; the
  // default refuses a `.html` request path such as `/404.html`.
  Jaspr.initializeApp();
  final library = PostLibrary.load(contentDirectory);

  const paths = [
    '/',
    '/de',
    '/how-a-post-is-checked',
    '/how-the-theme-reads-tokens',
    '/long-title-short-question',
    '/de/langer-titel-kurze-frage',
    '/de/so-wird-ein-beitrag-geprueft',
    '/de/so-liest-das-theme-die-tokens',
    '/404.html',
    '/de/404.html',
  ];

  for (final path in paths) {
    testServer('$path: structure and the constraints on the output', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final response = await tester.request(path);
      final body = response.body;
      final lang = path.startsWith('/de') ? 'de' : 'en';

      expect(response.statusCode, _httpOk);
      expect(RegExp('<h1[ >]').allMatches(body), hasLength(1));
      expect(body, contains('<html lang="$lang"'));
      expect(body, contains('class="skip" href="#main-content"'));
      expect(body, contains('id="main-content"'));
      expect(body, isNot(contains('<base')));
      // No executable script (the JSON-LD block is data), no inline style,
      // no style attribute.
      final scripts = RegExp('<script([^>]*)>').allMatches(body);
      expect(
        scripts.every(
          (m) => (m.group(1) ?? '').contains('application/ld+json'),
        ),
        isTrue,
      );
      expect(body, isNot(contains('<style')));
      expect(RegExp(r'\sstyle=').hasMatch(body), equals(false));
      // Every resource the page loads is on the site itself.
      for (final m in RegExp(
        r'<(?:link|img|source)[^>]*\s(?:href|src)="([^"]+)"[^>]*>',
      ).allMatches(body)) {
        final tag = m.group(0)!;
        final url = m.group(1)!;
        final loads =
            tag.contains('stylesheet') ||
            tag.contains('icon') ||
            tag.startsWith('<img') ||
            tag.startsWith('<source');
        if (loads) expect(url, contains(RegExp('^/')), reason: tag);
      }
    });
  }

  group('head metadata', () {
    testServer(
      'a post carries canonical, hreflang, x-default, Open Graph, Twitter and JSON-LD',
      (tester) async {
        tester.pumpComponent(App(library: library));
        final body = (await tester.request('/how-a-post-is-checked')).body;

        expect(body, contains('rel="canonical"'));
        expect(
          body,
          contains(
            '<link href="https://blog.example.com/how-a-post-is-checked/" rel="canonical"/>',
          ),
        );
        expect(
          body,
          contains(
            'hreflang="de" href="https://blog.example.com/de/so-wird-ein-beitrag-geprueft/"',
          ),
        );
        expect(body, contains('hreflang="x-default"'));
        expect(body, contains('<meta name="description"'));
        for (final tag in [
          'og:type" content="article',
          'og:title',
          'og:description',
          'og:url',
          'og:image"',
          'twitter:card" content="summary_large_image',
          'twitter:title',
          'twitter:image',
        ]) {
          expect(body, contains(tag), reason: tag);
        }
        // The card is the PNG, with its size and alternative text.
        const png = 'https://blog.example.com/og/en/how-a-post-is-checked.png';
        expect(body, contains('property="og:image" content="$png"'));
        expect(body, contains('name="twitter:image" content="$png"'));
        for (final tag in [
          'og:image:type" content="image/png"',
          'og:image:width" content="1200"',
          'og:image:height" content="630"',
          'og:image:alt" content="Share card: ',
          'twitter:image:alt" content="Share card: ',
        ]) {
          expect(body, contains(tag), reason: tag);
        }
        expect(body, isNot(contains('how-a-post-is-checked.svg')));
        expect(body, contains('"@type":"BlogPosting"'));
        expect(body, contains('"@type":"BreadcrumbList"'));
        expect(body, contains('type="application/atom+xml"'));
      },
    );

    testServer('a home page points its Open Graph image at the PNG card', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/de')).body;

      expect(
        body,
        contains(
          'property="og:image" content="https://blog.example.com/og/de/site.png"',
        ),
      );
      expect(body, contains('og:image:width" content="1200"'));
      expect(body, contains('twitter:image:alt" content="Vorschaubild: '));
      expect(body, contains('"@type":"ImageObject"'));
    });

    testServer('the 404 page is noindex and has no alternates or JSON-LD', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/404.html')).body;

      expect(body, contains('noindex'));
      expect(RegExp('<link[^>]*hreflang').hasMatch(body), isFalse);
      expect(body, isNot(contains('canonical')));
      expect(body, isNot(contains('ld+json')));
    });
  });

  group('a post with a "# " heading', () {
    testServer('the heading is the only h1, the title is in the metadata', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/long-title-short-question')).body;
      const heading = 'Can a post have a long title and a short question?';
      const title = 'Page title for search engines';

      expect(RegExp('<h1[ >]').allMatches(body), hasLength(1));
      expect(body, contains('<h1>$heading</h1>'));
      expect(body, contains('<title>$title'));
      expect(body, contains('content="$title'));
      expect(body, contains('"headline":"$title'));
      expect(
        body,
        contains(
          'hreflang="de" href="https://blog.example.com/de/langer-titel-kurze-frage/"',
        ),
      );
    });

    testServer('the home page lists the heading', (tester) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/')).body;

      expect(
        body,
        contains('>Can a post have a long title and a short question?<'),
      );
      expect(body, isNot(contains('>Page title for search engines')));
    });
  });

  group('front-matter sources', () {
    testServer('printed by default, left out when the switch is off', (
      tester,
    ) async {
      final post = library.bySlug(BlogLocale.en, 'how-a-post-is-checked')!;
      tester.pumpComponent(PostPage(post: post, library: library));
      final on = (await tester.request('/')).body;
      tester.pumpComponent(
        PostPage(post: post, library: library, showSources: false),
      );
      final off = (await tester.request('/')).body;

      expect(on, contains('id="sources"'));
      expect(on, contains('https://docs.jaspr.site/'));
      expect(off, isNot(contains('id="sources"')));
      expect(off, isNot(contains('https://docs.jaspr.site/')));
      expect(off, contains('class="qband"'));
    });
  });

  group('post page', () {
    testServer('band, answer box, both contents lists, next, sources, more', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/how-a-post-is-checked')).body;

      expect(body, contains('class="qband"'));
      expect(body, contains('<section class="answer" aria-label="In short">'));
      expect(body, contains('class="toc toc-wide"'));
      expect(body, contains('<details class="toc toc-small">'));
      expect(body, contains('Contents · 3 sections'));
      expect(body, contains('href="#what-the-front-matter-must-say"'));
      expect(body, contains('<section class="next">'));
      expect(body, contains('Next post'));
      expect(body, contains('<h2 id="sources">Sources</h2>'));
      expect(body, contains('More posts'));
      expect(body, contains('Updated 2 December 2026'));
      // The link to the other language is on the band.
      expect(
        body,
        contains('hreflang="de" href="/de/so-wird-ein-beitrag-geprueft/"'),
      );
      // A long code line is kept whole, one line per span.
      expect(
        body,
        contains('<span class="ln">en/how-a-post-is-checked.md:12:'),
      );
    });

    testServer('the German page uses the German furniture words', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/de/so-wird-ein-beitrag-geprueft'))
          .body;

      for (final word in [
        'Kurz gesagt',
        'Inhalt · 3 Abschnitte',
        'Nächster Beitrag',
        'Quellen',
        'Weitere Beiträge',
        'Hauptseite',
        'Zum Inhalt springen',
      ]) {
        expect(body, contains(word), reason: word);
      }
      expect(body, contains('hreflang="en" href="/how-a-post-is-checked/"'));
    });
  });

  group('home page', () {
    testServer('shows the newest post as band and box and lists the rest', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/')).body;

      expect(body, contains('Blog · 3 posts'));
      expect(body, contains('class="lead-q"'));
      expect(body, contains('<section class="answer" aria-label="In short">'));
      expect(body, contains('class="qlist"'));
      expect(body, contains('How does the theme read the design tokens?'));
      expect(body, contains('"@type":"Blog"'));
      expect(
        body,
        contains('hreflang="de" href="https://blog.example.com/de/"'),
      );
    });
  });

  group('header and footer', () {
    testServer('one row of links; footer slots left empty are omitted', (
      tester,
    ) async {
      tester.pumpComponent(App(library: library));
      final body = (await tester.request('/')).body;

      expect(body, contains('class="head-nav"'));
      expect(body, contains('<span class="host">example.com</span>'));
      expect(
        body,
        contains('<span class="short" aria-hidden="true">Main site</span>'),
      );
      expect(
        body,
        contains('<span class="short" aria-hidden="true">DE</span>'),
      );
      expect(body, contains('class="foot-descriptor"'));
      expect(body, contains('class="foot-bottom"'));
      expect(body, isNot(contains('foot-statement')));
      expect(body, isNot(contains('foot-notes')));
      expect(body, contains('href="/feed.xml"'));
    });
  });

  testServer('an unknown path renders the 404 of its language', (tester) async {
    tester.pumpComponent(App(library: library));

    expect(notFoundLocaleFor('/de/nope').code, 'de');
    expect(notFoundLocaleFor('/nope').code, 'en');
    expect(notFoundLocaleFor('/deutsch').code, 'en');
  });
}
