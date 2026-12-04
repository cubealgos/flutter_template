// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_late_keyword
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tooling/src/web_smoke_blog_cards.dart';

Uint8List _png(int width, int height) {
  final bytes = Uint8List(33)..setAll(0, [137, 80, 78, 71, 13, 10, 26, 10]);
  ByteData.sublistView(bytes)
    ..setUint32(16, width)
    ..setUint32(20, height);

  return bytes;
}

String _page(String url) =>
    '<head><meta property="og:image" content="$url"/>'
    '<meta property="og:image:width" content="1200"/>'
    '<meta property="og:image:height" content="630"/>'
    '<meta property="og:image:alt" content="Card"/>'
    '<meta name="twitter:image" content="$url"/>'
    '<meta name="twitter:image:alt" content="Card"/></head>';

void main() {
  late Directory site;
  setUp(() => site = Directory.systemTemp.createTempSync('blog_cards_test_'));
  tearDown(() => site.deleteSync(recursive: true));

  void write(String path, Object content) {
    final file = File(p.join(site.path, path))
      ..parent.createSync(recursive: true);
    if (content is String) {
      file.writeAsStringSync(content);
    } else {
      file.writeAsBytesSync(content as Uint8List);
    }
  }

  const url = 'https://blog.example.com/og/en/a.png';

  test('a page whose PNG is in the build and fully described passes', () {
    write('a/index.html', _page(url));
    write('og/en/a.png', _png(1200, 630));

    expect(blogCardProblems(site.path), isEmpty);
  });

  test('a PNG missing from the build output is reported', () {
    write('a/index.html', _page(url));

    expect(blogCardProblems(site.path), [
      'a/index.html: $url is not in the build output',
    ]);
  });

  test('a PNG of the wrong size or no PNG is reported', () {
    write('a/index.html', _page(url));
    write('og/en/a.png', _png(1200, 600));
    expect(blogCardProblems(site.path), [
      contains('og/en/a.png is not a 1200x630 PNG'),
    ]);

    write('og/en/a.png', 'not a png at all, but long enough to have a header');
    expect(blogCardProblems(site.path), [
      contains('og/en/a.png is not a 1200x630 PNG'),
    ]);
  });

  test('an og:image that is an SVG is reported', () {
    write('a/index.html', _page('https://blog.example.com/og/en/a.svg'));
    write('og/en/a.svg', _png(1200, 630));

    expect(blogCardProblems(site.path), [contains('is no PNG')]);
  });

  test('missing size or alternative text is reported', () {
    write('a/index.html', '<meta property="og:image" content="$url"/>');
    write('og/en/a.png', _png(1200, 630));

    expect(
      blogCardProblems(site.path),
      containsAll([
        contains('og:image:width'),
        contains('og:image:height'),
        contains('og:image:alt'),
        contains('twitter:image'),
        contains('twitter:image:alt'),
      ]),
    );
  });

  test('a page without og:image, and an empty build, are reported', () {
    expect(blogCardProblems(site.path), [contains('no page found')]);
    write('a/index.html', '<head></head>');

    expect(blogCardProblems(site.path), ['a/index.html: no og:image']);
  });
}
