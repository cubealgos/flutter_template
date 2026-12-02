// A line classifier and an inline scanner are branch tables by nature;
// splitting them would only scatter the rules.
// ignore_for_file: solid_lints/cyclomatic_complexity
// ignore_for_file: solid_lints/function_lines_of_code
// ignore_for_file: solid_lints/no_magic_number
// The file is the parser and the few types it returns; splitting the types
// off would only scatter one small model.
// ignore_for_file: solid_lints/prefer_match_file_name

/// The inline elements a post body may use: text, `code`, `**bold**` and
/// `[links](address)`.
sealed class Inline {
  const Inline();
}

/// Plain text. A line break inside a paragraph is a space.
class TextInline extends Inline {
  /// Creates a run of [text].
  const TextInline(this.text);

  /// The text, unescaped.
  final String text;
}

/// Inline code.
class CodeInline extends Inline {
  /// Creates a code span of [code].
  const CodeInline(this.code);

  /// The code, as written between the backticks.
  final String code;
}

/// Bold text.
class StrongInline extends Inline {
  /// Creates a bold run of [children].
  const StrongInline(this.children);

  /// What is bold: text, code or a link.
  final List<Inline> children;
}

/// A link.
class LinkInline extends Inline {
  /// Creates a link to [url] around [children].
  const LinkInline(this.children, this.url);

  /// The link text: text, code or bold.
  final List<Inline> children;

  /// The target: `https:`, `mailto:`, an anchor or a path on this site.
  final String url;
}

/// The block elements a post body may use: `##` headings, paragraphs, `-`
/// lists and fenced code.
sealed class Block {
  const Block();
}

/// A `##` heading, with the anchor id the contents list links to.
class HeadingBlock extends Block {
  /// Creates a heading.
  const HeadingBlock({required this.id, required this.text});

  /// The anchor id, unique within the post.
  final String id;

  /// The heading's plain text.
  final String text;
}

/// A paragraph.
class ParagraphBlock extends Block {
  /// Creates a paragraph of [children].
  const ParagraphBlock(this.children);

  /// The paragraph's inline content.
  final List<Inline> children;
}

/// A `-` list; it has one level and no numbering.
class ListBlock extends Block {
  /// Creates a list of [items].
  const ListBlock(this.items);

  /// The inline content of each item.
  final List<List<Inline>> items;
}

/// A fenced code block.
class CodeBlock extends Block {
  /// Creates a block of [lines] in [language].
  const CodeBlock({required this.lines, this.language});

  /// The language after the opening fence, or `null`.
  final String? language;

  /// The lines of code, as written.
  final List<String> lines;
}

/// A post body parsed to blocks, with the facts the page needs.
class ParsedBody {
  ParsedBody._({
    required this.blocks,
    required this.problems,
    required this.plainText,
    required this.heading,
  });

  /// Parses [source], the body of the file [fileName]. [firstLine] is the
  /// line of the file the body's first line sits on, so every problem names
  /// the right line. [reservedIds] are anchor ids the page uses itself.
  ///
  /// Never throws: whatever the body does outside the allowed subset is
  /// listed in [problems], each as `file:line: what is wrong`.
  factory ParsedBody.parse(
    String source, {
    required String fileName,
    int firstLine = 1,
    Set<String> reservedIds = const {},
  }) {
    final parser = _BlockParser(fileName, firstLine, {...reservedIds})
      ..run(source.replaceAll('\r\n', '\n').split('\n'));

    return ParsedBody._(
      blocks: parser.blocks,
      problems: parser.problems,
      plainText: parser.plain.toString(),
      heading: parser.heading,
    );
  }

  /// The blocks, in order.
  final List<Block> blocks;

  /// What is wrong with the body, one entry per problem; empty when valid.
  final List<String> problems;

  /// The text of the body without markup, for the reading time.
  final String plainText;

  /// The plain text of the one `# ` heading that opens the body, or `null`
  /// when the body does not start with one. It is not one of [blocks].
  final String? heading;

  /// The headings, the entries of the contents list.
  List<HeadingBlock> get sections => blocks.whereType<HeadingBlock>().toList();
}

const Map<String, String> _transliteration = {
  'ä': 'ae',
  'ö': 'oe',
  'ü': 'ue',
  'ß': 'ss',
};

/// Lowercases [text], transliterates German umlauts and turns every run of
/// other characters into one hyphen: `Wer hält den Schlüssel?` becomes
/// `wer-haelt-den-schluessel`.
String slugify(String text) {
  final folded = text
      .toLowerCase()
      .split('')
      .map((c) => _transliteration[c] ?? c)
      .join();

  return folded
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

final RegExp _headingLine = RegExp(r'^(#{1,6})(?:\s+(.*))?$');
final RegExp _numberedItem = RegExp(r'^\d+[.)](\s|$)');
final RegExp _thematicBreak = RegExp(r'^([-*_])(\s*\1){2,}$');
final RegExp _fenceInfo = RegExp(r'^[A-Za-z0-9_+-]*$');
final RegExp _safeLink = RegExp('^(https://|/(?!/)|#|mailto:)');

/// The two-space indent that continues a list item on the next line.
const String _itemIndent = '  ';

/// Reads a body line by line, keeping the paragraph and the list item that
/// are still open.
class _BlockParser {
  _BlockParser(this._fileName, this._firstLine, this._usedIds);

  final String _fileName;
  final int _firstLine;
  final Set<String> _usedIds;

  final List<Block> blocks = [];
  final List<String> problems = [];
  final StringBuffer plain = StringBuffer();

  /// The text of the opening `# ` heading, or `null`.
  String? heading;

  final List<String> _paragraph = [];
  int _paragraphLine = 0;
  final List<List<Inline>> _items = [];
  final List<String> _item = [];
  int _itemLine = 0;
  bool _inItem = false;

  void _report(int line, String message) =>
      problems.add('$_fileName:$line: $message');

  void run(List<String> lines) {
    var inComment = false;
    var commentLine = 0;
    var fenceLine = 0;
    String? fenceLanguage;
    List<String>? fence;

    for (final (index, raw) in lines.indexed) {
      final line = _firstLine + index;
      final open = fence;
      if (open != null) {
        if (raw.trimRight() == '```') {
          blocks.add(CodeBlock(language: fenceLanguage, lines: open));
          plain.writeln(open.join(' '));
          fence = null;
        } else {
          open.add(raw);
        }
        continue;
      }

      final stripped = _stripComments(raw, inComment);
      inComment = stripped.stillOpen;
      if (stripped.opened) commentLine = line;
      final text = stripped.text.trimRight();
      if (stripped.hadComment && text.trim().isEmpty) continue;
      if (text.trim().isEmpty) {
        _flush();
        continue;
      }

      if (text.startsWith('```')) {
        _flush();
        final info = text.substring(3).trim();
        if (!_fenceInfo.hasMatch(info)) {
          _report(line, 'the text after the opening ``` must be a language');
        }
        fenceLine = line;
        fenceLanguage = info.isEmpty ? null : info;
        fence = [];
        continue;
      }
      _blockLine(text, line);
    }

    if (fence != null) _report(fenceLine, 'the code block is never closed');
    if (inComment) _report(commentLine, 'the comment is never closed');
    _flush();
  }

  void _blockLine(String text, int line) {
    final trimmed = text.trimLeft();
    final indented = text.startsWith(_itemIndent);

    if (_inItem && indented) {
      if (trimmed.startsWith('- ')) {
        _report(line, 'nested lists are not allowed');
      }
      _item.add(trimmed);

      return;
    }
    if (trimmed.startsWith('~~~')) {
      _report(line, 'fenced code uses ```, not ~~~');
    } else if (_headingLine.firstMatch(text) case final match?) {
      _flush();
      _heading(match.group(1)?.length ?? 0, match.group(2)?.trim() ?? '', line);
    } else if (_thematicBreak.hasMatch(text.trim())) {
      _flush();
      _report(line, 'a horizontal rule is not allowed');
    } else if (text.startsWith('- ') || text == '-') {
      _flushParagraph();
      _flushItem();
      _inItem = true;
      _itemLine = line;
      _item.add(text.substring(text.length > 1 ? 2 : 1).trim());
    } else if (RegExp('^[*+] ').hasMatch(text)) {
      _flush();
      _report(line, 'lists use "- ", not "${text[0]} "');
    } else if (_paragraph.isEmpty && _numberedItem.hasMatch(text)) {
      _flush();
      _report(line, 'numbered lists are not allowed; use a "- " list');
    } else if (text.startsWith('>')) {
      _flush();
      _report(line, 'block quotes are not allowed');
    } else if (text.startsWith('|')) {
      _flush();
      _report(line, 'tables are not allowed');
    } else if (indented && _paragraph.isEmpty) {
      _report(line, 'indented code is not allowed; fence it with ```');
    } else {
      _flushList();
      if (_paragraph.isEmpty) _paragraphLine = line;
      _paragraph.add(trimmed);
    }
  }

  /// The `# ` heading: allowed once, as the first thing in the body.
  void _pageHeading(String text, int line) {
    if (heading != null) {
      _report(line, 'a post has one "#" heading, a second one is not allowed');

      return;
    }
    if (blocks.isNotEmpty) {
      _report(
        line,
        'a "#" heading is only allowed as the first line of the body; '
        'sections start at "##"',
      );

      return;
    }
    if (text.isEmpty) {
      _report(line, 'the heading is empty');

      return;
    }
    final inlines = _InlineParser(text, line, _report).parse();
    if (inlines.any((i) => i is! TextInline && i is! CodeInline)) {
      _report(line, 'headings are plain text (inline code is allowed)');
    }
    heading = _plainOf(inlines);
  }

  void _heading(int level, String text, int line) {
    if (level == 1) {
      _pageHeading(text, line);

      return;
    }
    if (level != 2) {
      _report(line, 'only "##" headings are allowed, not ${'#' * level}');

      return;
    }
    if (text.isEmpty) {
      _report(line, 'the heading is empty');

      return;
    }
    final inlines = _InlineParser(text, line, _report).parse();
    final plainText = _plainOf(inlines);
    if (inlines.any((i) => i is! TextInline && i is! CodeInline)) {
      _report(line, 'headings are plain text (inline code is allowed)');
    }
    final stem = slugify(plainText);
    final base = stem.isEmpty ? 'section' : stem;
    var id = base;
    for (var n = 2; !_usedIds.add(id); n++) {
      id = '$base-$n';
    }
    blocks.add(HeadingBlock(id: id, text: plainText));
    plain.writeln(plainText);
  }

  void _flush() {
    _flushParagraph();
    _flushList();
  }

  void _flushParagraph() {
    if (_paragraph.isEmpty) return;
    final inlines = _InlineParser(
      _paragraph.join('\n'),
      _paragraphLine,
      _report,
    ).parse();
    blocks.add(ParagraphBlock(inlines));
    plain.writeln(_plainOf(inlines));
    _paragraph.clear();
  }

  void _flushItem() {
    if (!_inItem) return;
    final inlines = _InlineParser(_item.join('\n'), _itemLine, _report).parse();
    if (inlines.isEmpty) _report(_itemLine, 'the list item is empty');
    _items.add(inlines);
    plain.writeln(_plainOf(inlines));
    _item.clear();
    _inItem = false;
  }

  void _flushList() {
    _flushItem();
    if (_items.isEmpty) return;
    blocks.add(ListBlock(List.of(_items)));
    _items.clear();
  }
}

/// The result of cutting the HTML comments out of one line.
typedef _Stripped = ({
  String text,
  bool stillOpen,
  bool opened,
  bool hadComment,
});

/// Cuts every `<!-- ... -->` out of [line]; [inComment] says the line starts
/// inside a comment that an earlier line opened.
_Stripped _stripComments(String line, bool inComment) {
  final out = StringBuffer();
  var open = inComment;
  var opened = false;
  var had = inComment;
  var pos = 0;
  while (pos < line.length) {
    if (open) {
      final end = line.indexOf('-->', pos);
      if (end == -1) {
        pos = line.length;
      } else {
        open = false;
        pos = end + 3;
      }
    } else {
      final start = line.indexOf('<!--', pos);
      if (start == -1) {
        out.write(line.substring(pos));
        pos = line.length;
      } else {
        out.write(line.substring(pos, start));
        open = true;
        opened = true;
        had = true;
        pos = start + 4;
      }
    }
  }

  return (
    text: out.toString(),
    stillOpen: open,
    opened: opened,
    hadComment: had,
  );
}

String _plainOf(List<Inline> inlines) => inlines
    .map(
      (inline) => switch (inline) {
        TextInline(:final text) => text,
        CodeInline(:final code) => code,
        StrongInline(:final children) => _plainOf(children),
        LinkInline(:final children) => _plainOf(children),
      },
    )
    .join();

/// Reads one paragraph, item or heading text into inline elements, reporting
/// everything outside the subset with the line it is on.
class _InlineParser {
  _InlineParser(this._text, this._firstLine, this._report);

  final String _text;
  final int _firstLine;
  final void Function(int line, String message) _report;
  int _pos = 0;

  int get _line =>
      _firstLine + '\n'.allMatches(_text.substring(0, _pos)).length;

  List<Inline> parse() => _sequence();

  List<Inline> _sequence({String? end}) {
    final out = <Inline>[];
    final text = StringBuffer();
    void flushText() {
      if (text.isEmpty) return;
      out.add(TextInline(text.toString().replaceAll('\n', ' ')));
      text.clear();
    }

    while (_pos < _text.length) {
      if (end != null && _text.startsWith(end, _pos)) {
        flushText();

        return out;
      }
      final char = _text[_pos];
      if (char == r'\' &&
          _pos + 1 < _text.length &&
          RegExp(r'[!-/:-@\[-`{-~]').hasMatch(_text[_pos + 1])) {
        text.write(_text[_pos + 1]);
        _pos += 2;
      } else if (char == '`') {
        flushText();
        out.add(_code());
      } else if (_text.startsWith('**', _pos)) {
        flushText();
        _pos += 2;
        final children = _sequence(end: '**');
        if (_text.startsWith('**', _pos)) {
          _pos += 2;
        } else {
          _report(_line, 'the bold text is never closed');
        }
        out.add(StrongInline(children));
      } else if (char == '*') {
        _report(_line, 'emphasis with * is not allowed; use **bold**');
        _pos++;
      } else if (char == '[') {
        flushText();
        out.add(_link());
      } else if (char == '<') {
        _report(
          _line,
          'HTML is not allowed in a post body; write < inside `code`',
        );
        _pos++;
      } else if (char == '!' && _text.startsWith('![', _pos)) {
        _report(_line, 'images are not allowed');
        _pos++;
      } else if (char == ']' && end != ']') {
        _report(_line, 'a ] must close a link [text](address)');
        _pos++;
      } else {
        text.write(char);
        _pos++;
      }
    }
    flushText();

    return out;
  }

  Inline _code() {
    final line = _line;
    if (_text.startsWith('``', _pos)) {
      _report(line, 'inline code uses single backticks');
      _pos = _text.length;

      return const CodeInline('');
    }
    final close = _text.indexOf('`', _pos + 1);
    if (close == -1) {
      _report(line, 'the code span is never closed');
      _pos = _text.length;

      return const CodeInline('');
    }
    final code = _text.substring(_pos + 1, close).replaceAll('\n', ' ');
    _pos = close + 1;
    if (code.trim().isEmpty) _report(line, 'the code span is empty');

    return CodeInline(code);
  }

  Inline _link() {
    final line = _line;
    _pos++;
    final children = _sequence(end: ']');
    if (!_text.startsWith('](', _pos)) {
      _report(line, 'a [ must start a link [text](address)');

      return LinkInline(children, '');
    }
    final close = _text.indexOf(')', _pos);
    final url = close == -1 ? '' : _text.substring(_pos + 2, close);
    if (close == -1) {
      _report(line, 'the link address is never closed');
      _pos = _text.length;
    } else {
      _pos = close + 1;
    }
    if (!_safeLink.hasMatch(url) || url.contains(RegExp(r'\s'))) {
      _report(
        line,
        'link "$url" must be https:, mailto:, an anchor or a site path',
      );
    }
    if (children.any((child) => child is LinkInline)) {
      _report(line, 'links cannot be nested');
    }

    return LinkInline(children, url);
  }
}
