// The card is one fixed-pixel layout; ShareCardTheme is the small type its
// builders read.
// ignore_for_file: solid_lints/function_lines_of_code
// ignore_for_file: solid_lints/prefer_match_file_name
// The card is laid out in fixed pixels (a 1200 x 630 canvas) and written as
// SVG fragments, so its coordinates are literals by nature.
// ignore_for_file: solid_lints/no_magic_number
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:blog/src/content/post.dart';
import 'package:blog/src/emit/xml_text.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site_config.dart';

/// The light-theme values a share card is drawn in, read from the generated
/// token file ([ShareCardTheme.fromTokensCss]) so the card never carries a
/// colour or a corner of its own.
class ShareCardTheme {
  /// Creates the value set.
  const ShareCardTheme({
    required this.background,
    required this.band,
    required this.surface,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.cut,
  });

  /// Reads the light (first `:root`) block of the generated `tokens.g.css`.
  /// Throws a [FormatException] naming the token that is missing.
  factory ShareCardTheme.fromTokensCss(String css) {
    final end = css.indexOf('@media');
    final light = end == -1 ? css : css.substring(0, end);
    String token(String name) {
      final match = RegExp('--$name:\\s*([^;]+);').firstMatch(light);
      if (match == null) throw FormatException('tokens.g.css has no --$name');

      return match.group(1)?.trim() ?? '';
    }

    return ShareCardTheme(
      background: token('color-bg'),
      band: token('color-bg-subtle'),
      surface: token('color-surface'),
      foreground: token('color-fg'),
      muted: token('color-muted'),
      accent: token('color-accent'),
      cut: int.tryParse(token('cut-md').replaceAll('px', '')) ?? 0,
    );
  }

  /// The page ground.
  final String background;

  /// The band behind the title.
  final String band;

  /// The fill of the answer box.
  final String surface;

  /// The text colour.
  final String foreground;

  /// Secondary text.
  final String muted;

  /// The rule on top of the answer box.
  final String accent;

  /// The corner cut of the answer box, in pixels.
  final int cut;
}

const int _width = 1200;
const int _height = 630;
const int _side = 72;
const int _boxHeight = 200;
const int _boxBottom = 48;
const int _boxTop = _height - _boxBottom - _boxHeight;
const int _overlap = 36;
const int _bandHeight = _boxTop + _overlap;
const int _titleChars = 30;
const int _titleLines = 3;
const int _titleStep = 64;
const int _textChars = 70;
const int _textLines = 3;

/// The 1200 x 630 share card of [post]: the brand and "Blog" on the band, the
/// title in display size and, overlapping the band's edge, the "In short"
/// box with the post's description.
String shareCardSvg(Post post, ShareCardTheme theme) => _card(
  theme,
  locale: post.locale,
  title: post.heading,
  answer: post.description,
);

/// The share card of a language's home page: the blog's name and its intro
/// line.
String siteCardSvg(BlogLocale locale, ShareCardTheme theme) {
  final strings = BlogStrings.of(locale);

  return _card(
    theme,
    locale: locale,
    title: strings.homeTitle,
    answer: strings.homeDescription,
  );
}

String _card(
  ShareCardTheme theme, {
  required BlogLocale locale,
  required String title,
  required String answer,
}) {
  final strings = BlogStrings.of(locale);
  final titleLines = wrapText(title, _titleChars, _titleLines);
  final answerLines = wrapText(answer, _textChars, _textLines);
  const lastBaseline = _bandHeight - 64;
  final firstBaseline = lastBaseline - (titleLines.length - 1) * _titleStep;
  final c = theme.cut;
  const w = _width - 2 * _side;
  final shape =
      '0,0 ${w - c},0 $w,$c $w,$_boxHeight $c,$_boxHeight 0,${_boxHeight - c}';
  final buffer = StringBuffer()
    ..writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" lang="${locale.code}" '
      'width="$_width" height="$_height" viewBox="0 0 $_width $_height" '
      'role="img" aria-label="${xmlEscape(title)}">',
    )
    ..writeln('<title>${xmlEscape(title)}</title>')
    ..writeln(
      '<style>'
      '.name{font:800 34px system-ui,sans-serif;fill:${theme.foreground}}'
      '.tag{font:400 22px ui-monospace,monospace;fill:${theme.muted}}'
      '.title{font:800 58px system-ui,sans-serif;fill:${theme.foreground}}'
      '.k{font:400 18px ui-monospace,monospace;fill:${theme.muted}}'
      '.a{font:400 26px system-ui,sans-serif;fill:${theme.foreground}}'
      '</style>',
    )
    ..writeln(
      '<rect width="$_width" height="$_height" fill="${theme.background}"/>',
    )
    ..writeln(
      '<rect width="$_width" height="$_bandHeight" fill="${theme.band}"/>',
    )
    ..writeln(
      '<text x="$_side" y="96" class="name">${xmlEscape(productName)}'
      '<tspan class="tag" dx="24">${xmlEscape(strings.brandSection)}</tspan>'
      '</text>',
    );
  for (final (index, line) in titleLines.indexed) {
    buffer.writeln(
      '<text x="$_side" y="${firstBaseline + index * _titleStep}" '
      'class="title">${xmlEscape(line)}</text>',
    );
  }
  buffer
    ..writeln('<g transform="translate($_side $_boxTop)">')
    ..writeln('<clipPath id="cut"><polygon points="$shape"/></clipPath>')
    ..writeln('<g clip-path="url(#cut)">')
    ..writeln('<rect width="$w" height="$_boxHeight" fill="${theme.accent}"/>')
    ..writeln(
      '<rect y="6" width="$w" height="${_boxHeight - 6}" '
      'fill="${theme.surface}"/>',
    )
    ..writeln('</g>')
    ..writeln(
      '<text x="28" y="52" class="k">${xmlEscape(strings.inShort)}</text>',
    );
  for (final (index, line) in answerLines.indexed) {
    buffer.writeln(
      '<text x="28" y="${94 + index * 36}" class="a">${xmlEscape(line)}</text>',
    );
  }
  buffer
    ..writeln('</g>')
    ..writeln('</svg>');

  return buffer.toString();
}

/// Breaks [text] at spaces into at most [maxLines] lines of about [maxChars]
/// characters; the last line ends in `…` when the text is cut.
List<String> wrapText(String text, int maxChars, int maxLines) {
  final lines = <String>[];
  var current = '';
  for (final word in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
    final candidate = current.isEmpty ? word : '$current $word';
    if (candidate.length > maxChars && current.isNotEmpty) {
      lines.add(current);
      current = word;
    } else {
      current = candidate;
    }
  }
  if (current.isNotEmpty) lines.add(current);
  if (lines.length <= maxLines) return lines;
  final kept = lines.take(maxLines).toList();
  kept[maxLines - 1] = '${kept[maxLines - 1]}…';

  return kept;
}
