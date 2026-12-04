// The card is one fixed-pixel layout written as CSS, so its coordinates are
// literals by nature; the file holds the card page, its browser and its writer.
// ignore_for_file: solid_lints/no_magic_number
// ignore_for_file: solid_lints/prefer_match_file_name
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/share_card.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:path/path.dart' as p;

/// The browser could not draw a card, or drew a wrong one.
class CardRenderException implements Exception {
  /// Creates the exception with its [message].
  const CardRenderException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => message;
}

/// What the build needs from a browser: a PNG of a card page, and the page's
/// DOM after its script measured the card.
abstract interface class CardPainter {
  /// Rasterises the HTML file at [html] to a PNG at [png].
  Future<void> render(String html, String png);

  /// The DOM of the HTML file at [html] after its script ran, as text.
  Future<String> dumpDom(String html);
}

/// The words of one card, and where its PNG goes (a path below `web/`).
typedef CardSource = ({
  String label,
  String png,
  String title,
  String answer,
  BlogLocale locale,
});

/// Every card of the site: one per post and one per language home.
List<CardSource> cardSources(PostLibrary library) => [
  for (final locale in siteLanguages)
    (
      label: '${locale.code} home',
      png: siteCardPngPath(locale),
      title: BlogStrings.of(locale).homeTitle,
      answer: BlogStrings.of(locale).homeDescription,
      locale: locale,
    ),
  for (final post in library.all)
    (
      label: '${post.locale.code}/${post.slug}',
      png: shareCardPngPath(post.locale, post.slug),
      title: post.heading,
      answer: post.description,
      locale: post.locale,
    ),
];

/// The HTML page of one card, 1200 x 630 and laid out like the SVG card
/// ([shareCardSvg]): the brand on the band, the title above the band's edge
/// and the answer box with its cut corner.
///
/// The fonts load from [fontBase] (a `file:` address of the self-hosted
/// font folder). The browser wraps the title; a short script lowers its size
/// in steps until it fits above the box, then writes what it measured into
/// `data-*` attributes of `<html>`: `data-title-fit` and `data-answer-fit`
/// (`ok` or `overflow`, at the smallest size), `data-fit` for both, and the
/// size and position (`data-title-right` is the title's right edge, which
/// must stay at or left of the box's right margin, x = 1128).
/// The build and the tests read them.
/// The script belongs to this throw-away page only, never to a page of the
/// site.
String shareCardHtml(
  CardSource card,
  ShareCardTheme theme, {
  required String fontBase,
}) {
  final strings = BlogStrings.of(card.locale);
  String esc(String s) => const HtmlEscape().convert(s);
  const side = 72;
  const boxHeight = 200;
  const boxTop = shareCardHeight - 48 - boxHeight;
  const bandHeight = boxTop + 36;
  const width = shareCardWidth - 2 * side;
  final c = theme.cut;
  final shape =
      'polygon(0 0,${width - c}px 0,${width}px ${c}px,'
      '${width}px ${boxHeight}px,${c}px ${boxHeight}px,'
      '0 ${boxHeight - c}px)';

  return '''
<!doctype html>
<html lang="${card.locale.code}"><head><meta charset="utf-8"><title>card</title><style>
@font-face{font-family:"Host Grotesk";font-weight:300 800;src:url("${fontBase}host-grotesk/HostGrotesk-wght.woff2") format("woff2")}
@font-face{font-family:"IBM Plex Mono";font-weight:400;src:url("${fontBase}ibm-plex-mono/IBMPlexMono-Regular.woff2") format("woff2")}
html,body{margin:0;padding:0}
body{position:relative;width:${shareCardWidth}px;height:${shareCardHeight}px;overflow:hidden;background:${theme.background};color:${theme.foreground};font-family:"Host Grotesk",sans-serif}
.band{position:absolute;left:0;top:0;width:${shareCardWidth}px;height:${bandHeight}px;background:${theme.band}}
.name{position:absolute;left:${side}px;top:56px;font-size:34px;line-height:40px;font-weight:800;white-space:nowrap}
.tag{margin-left:24px;font:400 22px "IBM Plex Mono",monospace;color:${theme.muted}}
.title-box{position:absolute;left:${side}px;top:116px;width:${width}px;height:${bandHeight - 64 - 116 + 14}px;display:flex;flex-direction:column;justify-content:flex-end}
h1{margin:0;font-size:58px;line-height:64px;font-weight:800;overflow-wrap:anywhere}
.box{position:absolute;left:${side}px;top:${boxTop}px;width:${width}px;height:${boxHeight}px;background:linear-gradient(${theme.accent} 0 6px,${theme.surface} 6px);clip-path:$shape}
.k{position:absolute;left:28px;top:34px;font:400 18px/24px "IBM Plex Mono",monospace;color:${theme.muted}}
.a{position:absolute;left:28px;top:68px;width:${width - 56}px;margin:0;font-size:26px;line-height:36px;font-weight:400}
</style></head><body>
<div class="band"></div>
<div class="name">${esc(productName)}<span class="tag">${esc(strings.brandSection)}</span></div>
<div class="title-box"><h1>${esc(card.title)}</h1></div>
<div class="box"><div class="k">${esc(strings.inShort)}</div><p class="a">${esc(card.answer)}</p></div>
<script>
document.fonts.ready.then(function () {
  var h = document.querySelector('h1');
  var box = document.querySelector('.title-box');
  var a = document.querySelector('.a');
  var size = 58;
  function titleFits() {
    return h.offsetHeight <= box.clientHeight &&
      h.scrollWidth <= h.clientWidth &&
      h.getBoundingClientRect().right <= ${side + width};
  }
  while (!titleFits() && size > 30) {
    size -= 2;
    h.style.fontSize = size + 'px';
    h.style.lineHeight = Math.round(size * 1.1) + 'px';
  }
  var r = h.getBoundingClientRect();
  var d = document.documentElement.dataset;
  var answerFits = a.offsetTop + a.offsetHeight <= $boxHeight - 12;
  d.titleFit = titleFits() ? 'ok' : 'overflow';
  d.answerFit = answerFits ? 'ok' : 'overflow';
  d.fit = titleFits() && answerFits ? 'ok' : 'overflow';
  d.size = String(size);
  d.titleTop = String(Math.round(r.top));
  d.titleBottom = String(Math.round(r.bottom));
  d.titleRight = String(Math.round(r.right));
  d.titleLines = String(Math.round(r.height / parseFloat(h.style.lineHeight || '64')));
  d.answerBottom = String(a.getBoundingClientRect().bottom);
});
</script>
</body></html>
''';
}

/// The browser that rasterises the cards: headless Chrome or Chromium.
class CardBrowser implements CardPainter {
  /// A browser at [executable].
  const CardBrowser(this.executable);

  /// The path of the browser's executable.
  final String executable;

  static const List<String> _flags = [
    '--headless',
    '--no-sandbox',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    '--font-render-hinting=none',
    '--virtual-time-budget=4000',
    '--window-size=$shareCardWidth,$shareCardHeight',
  ];

  /// The first browser found: `CHROME` (as `web_smoke` reads it), then a
  /// well-known name on `PATH`, then the macOS application. Null if none.
  static CardBrowser? find({Map<String, String>? environment}) {
    final env = environment ?? Platform.environment;
    final chrome = env['CHROME'];
    if (chrome != null && chrome.isNotEmpty) return CardBrowser(chrome);
    const names = [
      'google-chrome',
      'google-chrome-stable',
      'chromium',
      'chromium-browser',
    ];
    final path = (env['PATH'] ?? '').split(Platform.isWindows ? ';' : ':');
    for (final name in names) {
      for (final dir in path.where((d) => d.isNotEmpty)) {
        if (File(p.join(dir, name)).existsSync()) {
          return CardBrowser(p.join(dir, name));
        }
      }
    }
    const mac = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

    return File(mac).existsSync() ? const CardBrowser(mac) : null;
  }

  Future<ProcessResult> _run(List<String> arguments) async {
    try {
      return await Process.run(executable, arguments);
    } on ProcessException catch (error) {
      throw CardRenderException(
        'cannot start the browser "$executable": ${error.message}',
      );
    }
  }

  /// Rasterises [html] to a PNG at [png]. Throws a [CardRenderException]
  /// when the browser fails.
  @override
  Future<void> render(String html, String png) async {
    final result = await _run([
      ..._flags,
      '--screenshot=$png',
      Uri.file(html).toString(),
    ]);
    if (result.exitCode != 0 || !File(png).existsSync()) {
      throw CardRenderException(
        '$executable could not render $html (exit ${result.exitCode}): '
        '${result.stderr}',
      );
    }
  }

  @override
  Future<String> dumpDom(String html) async {
    final result = await _run([
      ..._flags,
      '--dump-dom',
      Uri.file(html).toString(),
    ]);
    if (result.exitCode != 0) {
      throw CardRenderException(
        '$executable could not load $html (exit ${result.exitCode}): '
        '${result.stderr}',
      );
    }

    return result.stdout as String;
  }
}

/// The parts of a card that the browser measured as not fitting, from the
/// card page's [dom]: `title`, `answer`, or both. Empty when it fits.
/// Throws a [CardRenderException] when the DOM carries no measurement (the
/// page's script did not run).
List<String> overflowingParts(String dom) {
  final tag = RegExp('<html[^>]*>').firstMatch(dom)?.group(0) ?? '';
  String? read(String name) =>
      RegExp('data-$name="([^"]*)"').firstMatch(tag)?.group(1);
  final title = read('title-fit');
  final answer = read('answer-fit');
  if (title == null || answer == null) {
    throw const CardRenderException('the card page was not measured');
  }

  return [if (title != 'ok') 'title', if (answer != 'ok') 'answer'];
}

/// Writes the PNG of every card of [library] below [webDirectory], through
/// [painter], and returns the paths it wrote. Each card is measured first:
/// a [CardRenderException] names the card (`de/slug` or `de home`) and the
/// part that does not fit (title or answer) at the smallest size, and
/// nothing is written for it. It also names the first file that is not a
/// [shareCardWidth] x [shareCardHeight] PNG.
///
/// The fonts are the self-hosted ones in `fonts/` below [webDirectory];
/// nothing is fetched.
Future<List<String>> writeShareCardPngs({
  required PostLibrary library,
  required ShareCardTheme theme,
  required Directory webDirectory,
  required CardPainter painter,
}) async {
  final scratch = Directory.systemTemp.createTempSync('blog_cards_');
  final written = <String>[];
  try {
    final fontBase = Uri.directory(p.join(webDirectory.absolute.path, 'fonts'))
        .toString();
    for (final (index, card) in cardSources(library).indexed) {
      final html = File(p.join(scratch.path, 'card-$index.html'))
        ..writeAsStringSync(shareCardHtml(card, theme, fontBase: fontBase));
      final png = File(p.join(webDirectory.path, card.png.substring(1)));
      png.parent.createSync(recursive: true);
      final overflow = overflowingParts(await painter.dumpDom(html.path));
      if (overflow.isNotEmpty) {
        throw CardRenderException(
          'share card ${card.label}: the ${overflow.join(' and the ')} '
          'does not fit the card; shorten it',
        );
      }
      await painter.render(html.path, png.path);
      final size = pngSize(png.readAsBytesSync());
      if (size?.width != shareCardWidth || size?.height != shareCardHeight) {
        throw CardRenderException(
          '${png.path} is not a ${shareCardWidth}x$shareCardHeight PNG',
        );
      }
      written.add(card.png);
    }
  } finally {
    scratch.deleteSync(recursive: true);
  }

  return written;
}

/// Width and height from a PNG's IHDR chunk, or null if [bytes] is no PNG.
({int width, int height})? pngSize(Uint8List bytes) {
  const signature = [137, 80, 78, 71, 13, 10, 26, 10];
  if (bytes.length < 24) return null;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) return null;
  }
  final data = ByteData.sublistView(bytes);

  return (width: data.getUint32(16), height: data.getUint32(20));
}
