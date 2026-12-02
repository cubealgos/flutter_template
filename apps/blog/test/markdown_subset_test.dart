// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity
// ignore_for_file: lines_longer_than_80_chars

import 'package:blog/src/content/markdown_subset.dart';
import 'package:test/test.dart';

ParsedBody parse(String source) =>
    ParsedBody.parse(source, fileName: 'en/x.md', firstLine: 10);

void main() {
  group('allowed elements', () {
    test('headings, paragraphs, lists, code, bold, links', () {
      final body = parse(
        '## Heading\n\nText with `code`, **bold** and [a link](https://a.example/).\n\n'
        '- one\n- two\n  continued\n\n```dart\nvar a = 1;\n\n  indented\n```\n',
      );

      expect(body.problems, isEmpty);
      expect(body.blocks.map((b) => b.runtimeType.toString()), [
        'HeadingBlock',
        'ParagraphBlock',
        'ListBlock',
        'CodeBlock',
      ]);
      final list = body.blocks[2] as ListBlock;
      expect(list.items, hasLength(2));
      final code = body.blocks[3] as CodeBlock;
      expect(code.language, 'dart');
      expect(code.lines, ['var a = 1;', '', '  indented']);
      final paragraph = body.blocks[1] as ParagraphBlock;
      expect(paragraph.children.whereType<CodeInline>(), hasLength(1));
      expect(paragraph.children.whereType<StrongInline>(), hasLength(1));
      expect(
        paragraph.children.whereType<LinkInline>().single.url,
        'https://a.example/',
      );
    });

    test('link targets: https, mailto, anchor and site path', () {
      final body = parse(
        '[a](https://x.example) [b](mailto:a@x.example) [c](#d) [e](/f/)',
      );

      expect(body.problems, isEmpty);
    });

    test('an HTML comment renders nothing, on its own lines or inline', () {
      final body = parse(
        'Before <!-- gone --> after.\n\n<!--\nmulti\nline\n-->\n\nNext.\n',
      );

      expect(body.problems, isEmpty);
      expect(body.plainText, isNot(contains('gone')));
      expect(body.plainText, isNot(contains('multi')));
      expect(body.blocks, hasLength(2));
    });

    test('a comment line inside a paragraph does not split it', () {
      final body = parse('one\n<!-- note -->\ntwo\n');

      expect(body.blocks, hasLength(1));
    });

    test('markers inside a code block are literal', () {
      final body = parse(
        '```\n# not a heading\n<b>raw</b> <!-- kept -->\n```\n',
      );

      expect(body.problems, isEmpty);
      expect(
        (body.blocks.single as CodeBlock).lines.last,
        contains('<!-- kept -->'),
      );
    });

    test('a backslash escapes punctuation', () {
      final body = parse(r'a \* b \[c\]');

      expect(body.problems, isEmpty);
      expect(body.plainText.trim(), 'a * b [c]');
    });
  });

  group('rejected elements name the file and the line', () {
    final cases = <String, String>{
      '## A\n\n# Late': 'only allowed as the first line',
      '# One\n\n# Two': 'a second one is not allowed',
      'text\n\n# After text': 'only allowed as the first line',
      '# ': 'the heading is empty',
      '# **bold**': 'headings are plain text',
      '### Deep': 'only "##" headings',
      '## ': 'the heading is empty',
      '## **bold** heading': 'headings are plain text',
      '1. one': 'numbered lists',
      '* one': 'lists use "- "',
      '> quote': 'block quotes',
      '| a | b |': 'tables',
      '---': 'horizontal rule',
      '~~~\ncode\n~~~': 'uses ```',
      '    indented': 'indented code',
      '![alt](/a.png)': 'images are not allowed',
      '<div>x</div>': 'HTML is not allowed',
      'a *b* c': 'emphasis with *',
      'a **open': 'bold text is never closed',
      'a `open': 'code span is never closed',
      'a ``double`` b': 'single backticks',
      'a [open](https://x.example': 'link address is never closed',
      'a [no target] b': 'must start a link',
      'a ] b': 'must close a link',
      '[a](http://x.example)': 'must be https:',
      '[a](//x.example)': 'must be https:',
      '[a](javascript:alert)': 'must be https:',
      '[[a](https://x.example)](https://y.example)': 'cannot be nested',
      '- a\n  - nested': 'nested lists',
      '```py thon\ncode\n```': 'must be a language',
      '```\nnever closed': 'code block is never closed',
      '<!-- never closed': 'comment is never closed',
    };
    for (final MapEntry(key: source, value: message) in cases.entries) {
      test(source.replaceAll('\n', r'\n'), () {
        final problems = parse(source).problems;

        expect(problems, isNotEmpty);
        expect(problems.first, startsWith('en/x.md:1'));
        expect(problems.join('\n'), contains(message));
      });
    }

    test('the line is the file line, counted from firstLine', () {
      final problems = parse('fine\n\nfine\n\n> quote\n').problems;

      expect(problems.single, startsWith('en/x.md:14:'));
    });

    test('a problem inside a multi-line paragraph names its own line', () {
      final problems = parse('one\ntwo *three*\n').problems;

      expect(problems, isNotEmpty);
      expect(problems.every((p) => p.startsWith('en/x.md:11:')), isTrue);
    });

    test('every problem is collected, not only the first', () {
      expect(parse('### a\n\n> b\n\n| c |\n').problems, hasLength(3));
    });
  });

  group('numbers at the start of a line', () {
    test('a continuation line starting "128." is paragraph text', () {
      final body = parse('The limit is\n128. That is all.\n');

      expect(body.problems, isEmpty);
      expect(body.blocks.single, isA<ParagraphBlock>());
      expect(body.plainText, contains('128. That is all.'));
    });

    test('a block that starts with "N." still fails with file and line', () {
      expect(
        parse('text\n\n1. one\n').problems.single,
        startsWith('en/x.md:12: numbered lists are not allowed'),
      );
      expect(
        parse('128. one\n').problems.single,
        startsWith('en/x.md:10: numbered lists'),
      );
    });
  });

  group('the page heading', () {
    test('a first-line "# " heading is kept apart from the blocks', () {
      final body = parse('<!-- c -->\n# What is `x`?\n\ntext\n\n## Part\n');

      expect(body.problems, isEmpty);
      expect(body.heading, 'What is x?');
      expect(body.blocks.map((b) => b.runtimeType.toString()), [
        'ParagraphBlock',
        'HeadingBlock',
      ]);
      expect(body.sections.single.id, 'part');
    });

    test('without one the heading is null', () {
      expect(parse('## A\n').heading, isNull);
    });

    test('the problem names the line of the second heading', () {
      expect(
        parse('# One\n\n# Two\n').problems.single,
        startsWith('en/x.md:12: a post has one'),
      );
    });
  });

  group('headings', () {
    test('ids are unique, transliterate umlauts and avoid reserved ids', () {
      final body = ParsedBody.parse(
        '## Wer hält den Schlüssel?\n\n## Same\n\n## Same\n\n## Sources\n\n## ??\n',
        fileName: 'x.md',
        reservedIds: {'sources'},
      );

      expect(body.sections.map((s) => s.id), [
        'wer-haelt-den-schluessel',
        'same',
        'same-2',
        'sources-2',
        'section',
      ]);
    });

    test('slugify folds case, umlauts and punctuation', () {
      expect(slugify('Größe & Maß!'), 'groesse-mass');
    });
  });
}
