// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity
// ignore_for_file: lines_longer_than_80_chars

import 'dart:io';
import 'dart:typed_data';

import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/share_card.dart';
import 'package:blog/src/emit/share_card_png.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';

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
''';

/// Twelve long German words: the longest title the card has to hold.
const String _twelveLongWords =
    'Datenschutzfolgenabschätzungsverfahren Arbeitsunfähigkeitsbescheinigung '
    'Rechtsschutzversicherungsgesellschaften Geschwindigkeitsbegrenzungsschilder '
    'Bundesausbildungsförderungsgesetz Straßenverkehrsordnungsänderungen '
    'Haftpflichtversicherungsnachweise Wirtschaftsprüfungsgesellschaftsvorschriften '
    'Kraftfahrzeugzulassungsverordnung Umweltverträglichkeitsprüfungsgesetz '
    'Gesundheitsversorgungsweiterentwicklungsgesetz Mehrwertsteuererstattungsanträge';

/// A PNG header of [width] x [height] and nothing else: all the writer reads.
Uint8List _png(int width, int height) {
  final header = ByteData(8)
    ..setUint32(0, width)
    ..setUint32(4, height);

  return Uint8List.fromList([
    ...const [137, 80, 78, 71, 13, 10, 26, 10],
    ...List.filled(8, 0),
    ...header.buffer.asUint8List(),
    ...List.filled(9, 0),
  ]);
}

void main() {
  final theme = ShareCardTheme.fromTokensCss(_tokens);
  final library = PostLibrary.fromPosts([
    parsePost(postSource(slug: 'en-one', description: 'Fish & <chips>')),
    parsePost(
      postSource(slug: 'de-eins', lang: 'de'),
      folder: BlogLocale.de,
    ),
  ]);

  group('card sources', () {
    test('one card per post and one per language home, at the PNG path', () {
      final cards = cardSources(library);

      expect(
        cards.map((c) => c.png),
        unorderedEquals([
          for (final locale in siteLanguages) siteCardPngPath(locale),
          '/og/en/en-one.png',
          '/og/de/de-eins.png',
        ]),
      );
      expect(cards.every((c) => c.png.endsWith('.png')), isTrue);
    });
  });

  group('card html', () {
    final card = cardSources(library)
        .firstWhere((c) => c.png.contains('en-one'));
    final html = shareCardHtml(card, theme, fontBase: 'file:///f/');

    test('draws in the theme colours and loads fonts only from the folder', () {
      for (final colour in [
        '#f5f6fa',
        '#e7ebf3',
        '#12151c',
        '#5b6478',
        '#3b4fe0',
      ]) {
        expect(html, contains(colour), reason: colour);
      }
      expect(
        html,
        contains('url("file:///f/host-grotesk/HostGrotesk-wght.woff2")'),
      );
      expect(
        html,
        contains('url("file:///f/ibm-plex-mono/IBMPlexMono-Regular.woff2")'),
      );
      expect(html, isNot(contains('http')));
    });

    test('escapes the post text', () {
      expect(html, contains('Fish &amp; &lt;chips&gt;'));
      expect(html, isNot(contains('<chips>')));
    });
  });

  group('writeShareCardPngs', () {
    late Directory web;
    setUp(() => web = Directory.systemTemp.createTempSync('blog_png_test_'));
    tearDown(() => web.deleteSync(recursive: true));

    test('writes a PNG for every card through the renderer', () async {
      final rendered = <String>[];
      final written = await writeShareCardPngs(
        library: library,
        theme: theme,
        webDirectory: web,
        render: (html, png) async {
          rendered.add(File(html).readAsStringSync());
          File(png).writeAsBytesSync(_png(1200, 630));
        },
      );

      expect(written, cardSources(library).map((c) => c.png));
      for (final path in written) {
        expect(File(p.join(web.path, path.substring(1))).existsSync(), isTrue);
      }
      expect(rendered, hasLength(written.length));
      expect(rendered.any((h) => h.contains('Fish &amp;')), isTrue);
    });

    test('fails naming the file when the PNG has the wrong size', () {
      expect(
        writeShareCardPngs(
          library: library,
          theme: theme,
          webDirectory: web,
          render: (_, png) async => File(png).writeAsBytesSync(_png(1200, 600)),
        ),
        throwsA(
          isA<CardRenderException>().having(
            (e) => e.message,
            'message',
            allOf(contains('site.png'), contains('1200x630')),
          ),
        ),
      );
    });

    test('fails when the file is no PNG at all', () {
      expect(
        writeShareCardPngs(
          library: library,
          theme: theme,
          webDirectory: web,
          render: (_, png) async => File(png).writeAsStringSync('<svg/>'),
        ),
        throwsA(isA<CardRenderException>()),
      );
    });
  });

  group('pngSize', () {
    test('reads the header and refuses anything else', () {
      expect(pngSize(_png(1200, 630)), (width: 1200, height: 630));
      expect(pngSize(Uint8List(40)), isNull);
      expect(pngSize(Uint8List(3)), isNull);
    });
  });

  group('CardBrowser.find', () {
    test('takes CHROME first', () {
      expect(
        CardBrowser.find(environment: {'CHROME': '/x/chrome', 'PATH': ''})
            ?.executable,
        '/x/chrome',
      );
    });

    test('finds a well-known name on PATH, or nothing', () {
      final dir = Directory.systemTemp.createTempSync('blog_path_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File(p.join(dir.path, 'chromium')).writeAsStringSync('');

      expect(
        CardBrowser.find(environment: {'PATH': dir.path})?.executable,
        p.join(dir.path, 'chromium'),
      );
      expect(
        CardBrowser.find(environment: {'PATH': '/nonexistent'})?.executable,
        anyOf(isNull, contains('Google Chrome')),
      );
    });
  });

  // The cases below run the real browser. Without one they are skipped
  // locally; on CI (`CI=true`) a missing browser fails them, so the proof
  // cannot vanish silently.
  final browser = CardBrowser.find();
  final ci = Platform.environment['CI'] == 'true';
  final skip = browser == null && !ci
      ? 'no Chrome or Chromium (set CHROME)'
      : null;

  group('with the real browser', () {
    late Directory scratch;
    setUp(() => scratch = Directory.systemTemp.createTempSync('blog_chrome_'));
    tearDown(() => scratch.deleteSync(recursive: true));

    /// What the card page measured about [title], read from `<html data-*>`.
    Future<Map<String, String>> measure(String title) async {
      final card = (
        png: '/og/de/x.png',
        title: title,
        answer: 'Kurz und knapp.',
        locale: BlogLocale.de,
      );
      final file = File(p.join(scratch.path, 'card.html'))
        ..writeAsStringSync(
          shareCardHtml(
            card,
            theme,
            fontBase: Uri.directory(p.absolute('web', 'fonts')).toString(),
          ),
        );
      final dom = await browser!.dumpDom(file.path);
      final tag = RegExp('<html[^>]*>').firstMatch(dom)!.group(0)!;

      return {
        for (final m in RegExp('data-([a-z-]+)="([^"]*)"').allMatches(tag))
          m.group(1)!: m.group(2)!,
      };
    }

    test('a title of twelve long German words wraps inside the card', () async {
      final m = await measure(_twelveLongWords);

      expect(m['fit'], 'ok');
      // It shrank to fit, more than three lines, no line cut or overlapping:
      // the title sits below the brand and above the answer box.
      expect(int.parse(m['size']!), lessThan(58));
      expect(int.parse(m['title-lines']!), greaterThan(3));
      expect(int.parse(m['title-top']!), greaterThanOrEqualTo(100));
      expect(int.parse(m['title-bottom']!), lessThanOrEqualTo(630 - 48 - 200));
    }, skip: skip);

    test('a short title keeps the full size on two lines at most', () async {
      final m = await measure('Kann ein Beitrag einen langen Titel haben?');

      expect(m['fit'], 'ok');
      expect(m['size'], '58');
      expect(int.parse(m['title-lines']!), lessThanOrEqualTo(2));
    }, skip: skip);

    test('a title that cannot fit at the smallest size is reported', () async {
      final m = await measure(List.filled(60, _twelveLongWords).join(' '));

      expect(m['fit'], 'overflow');
    }, skip: skip);

    test(
      'every post and home of the content folder gets a 1200 x 630 PNG',
      () async {
        final real = PostLibrary.load(contentDirectory);
        final web = Directory(p.join(scratch.path, 'web'));
        Link(p.join(web.path, 'fonts'))
            .createSync(p.absolute('web', 'fonts'), recursive: true);
        final theme = ShareCardTheme.fromTokensCss(
          File(p.join('web', 'tokens.g.css')).readAsStringSync(),
        );

        final written = await writeShareCardPngs(
          library: real,
          theme: theme,
          webDirectory: web,
          render: browser!.render,
        );

        expect(written, hasLength(real.all.length + siteLanguages.length));
        for (final post in real.all) {
          final file = File(
            p.join(
              web.path,
              shareCardPngPath(post.locale, post.slug).substring(1),
            ),
          );
          expect(pngSize(file.readAsBytesSync()), (width: 1200, height: 630));
        }
        for (final locale in siteLanguages) {
          final file = File(
            p.join(web.path, siteCardPngPath(locale).substring(1)),
          );
          expect(pngSize(file.readAsBytesSync()), (width: 1200, height: 630));
        }
      },
      skip: skip,
    );
  });
}
