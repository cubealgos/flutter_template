// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity

import 'package:blog/src/content/content_exception.dart';
import 'package:blog/src/content/markdown_subset.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:test/test.dart';

import 'support.dart';

List<String> problemsOf(
  String source, {
  BlogLocale folder = BlogLocale.en,
  Set<String> ignored = const {},
}) {
  try {
    parsePost(source, folder: folder, ignored: ignored);
  } on ContentException catch (e) {
    return e.problems;
  }

  return const [];
}

void main() {
  test('parses a valid post with every optional field', () {
    final post = parsePost(
      postSource(
        extra:
            'updated: 2026-12-03\ntranslation: key\nnext: other\n'
            'sources:\n  - title: S\n    url: https://s.example/\n    note: n\n',
      ),
    );

    expect(post.slug, 'a-post');
    expect(post.locale, BlogLocale.en);
    expect(post.isoDate, '2026-12-01');
    expect(post.isoModified, '2026-12-03');
    expect(post.translationKey, 'key');
    expect(post.nextSlug, 'other');
    expect(post.sources.single.note, 'n');
    expect(post.path, '/a-post/');
    expect(post.readingMinutes, 1);
  });

  test('a first-line "# " heading is the heading; title stays the title', () {
    final post = parsePost(
      postSource(body: '# The question?\n\n## One\n\nt\n'),
    );

    expect(post.title, 'A title');
    expect(post.heading, 'The question?');
    expect(post.body.blocks.whereType<HeadingBlock>().single.text, 'One');
  });

  test('without the heading, the title is the heading', () {
    expect(parsePost(postSource()).heading, 'A title');
  });

  test('a body of only the heading is empty', () {
    expect(
      problemsOf(postSource(body: '# Only\n')).single,
      contains('body is empty'),
    );
  });

  test('a misplaced or second "# " heading fails with file and line', () {
    expect(
      problemsOf(postSource(body: 'Text.\n\n# Late\n')).single,
      startsWith('en/a-post.md:10: a "#" heading is only allowed'),
    );
    expect(
      problemsOf(postSource(body: '# One\n\n# Two\n')).single,
      startsWith('en/a-post.md:10: a post has one'),
    );
  });

  test('the pairing field is configurable', () {
    final source = postSource(extra: 'topic: t\n');
    final post = Post.parse(
      source,
      folder: BlogLocale.en,
      fileName: 'en/a-post.md',
      translationField: 'topic',
    );

    expect(post.translationKey, 't');
    expect(
      problemsOf(source).single,
      contains('unknown front matter field "topic"'),
    );
    expect(
      () => Post.parse(
        postSource(extra: 'translation: t\n'),
        folder: BlogLocale.en,
        fileName: 'en/a-post.md',
        translationField: 'topic',
      ),
      throwsA(isA<ContentException>()),
    );
  });

  test('the default language lives at /, another under its code', () {
    expect(parsePost(postSource()).path, '/a-post/');
    expect(
      parsePost(postSource(lang: 'de'), folder: BlogLocale.de).path,
      '/de/a-post/',
    );
  });

  test('reading time rounds up at 200 words per minute', () {
    final words = List.filled(401, 'word').join(' ');

    expect(parsePost(postSource(body: '$words\n')).readingMinutes, 3);
  });

  group('front matter', () {
    test('a missing block fails with the file', () {
      expect(problemsOf('no front matter'), [
        'en/a-post.md:1: the file must start with a "---" front matter block',
      ]);
    });

    test('an unknown field fails with its line; an ignored one passes', () {
      final source = postSource(extra: 'topic: x\n');

      expect(
        problemsOf(source).single,
        'en/a-post.md:7: unknown front matter field "topic"',
      );
      expect(problemsOf(source, ignored: {'topic'}), isEmpty);
    });

    test('a missing required field fails', () {
      final source = postSource().replaceFirst('title: A title\n', '');

      expect(
        problemsOf(source).single,
        contains('front matter "title" is missing'),
      );
    });

    test('a description over 155 characters fails, exactly 155 passes', () {
      expect(problemsOf(postSource(description: 'x' * 155)), isEmpty);
      expect(
        problemsOf(postSource(description: 'x' * 156)).single,
        contains('description is 156 characters, at most 155'),
      );
    });

    test('bad slug, reserved slug, bad date, impossible date', () {
      expect(
        problemsOf(postSource(slug: 'Bad_Slug')).single,
        contains('lowercase'),
      );
      expect(problemsOf(postSource(slug: 'og')).single, contains('reserved'));
      expect(problemsOf(postSource(slug: 'de')).single, contains('reserved'));
      expect(
        problemsOf(postSource(date: '1 Dec 2026')).single,
        contains('YYYY-MM-DD'),
      );
      expect(
        problemsOf(postSource(date: '2026-02-30')).single,
        contains('real calendar date'),
      );
    });

    test('lang must be configured and match the folder', () {
      expect(
        problemsOf(postSource(lang: 'fr')).single,
        contains('not a configured language'),
      );
      expect(
        problemsOf(postSource(lang: 'de')).single,
        contains('does not match the folder content/en/'),
      );
    });

    test('updated before date, next naming itself', () {
      expect(
        problemsOf(postSource(extra: 'updated: 2026-11-01\n')).single,
        contains('"updated" is before "date"'),
      );
      expect(
        problemsOf(postSource(extra: 'next: a-post\n')).single,
        contains('names the post itself'),
      );
    });

    test('invalid YAML and a non-mapping fail', () {
      expect(
        problemsOf('---\na: [\n---\nbody').single,
        contains('not valid YAML'),
      );
      expect(
        problemsOf('---\n- a\n---\nbody').single,
        contains('must be a mapping'),
      );
    });

    test('sources are checked: shape, https, unknown field', () {
      String withSources(String list) => postSource(extra: 'sources:\n$list');

      expect(
        problemsOf(withSources('  - just text\n')).single,
        contains('needs "title" and "url"'),
      );
      expect(
        problemsOf(withSources('  - title: T\n    url: http://x.example\n'))
            .single,
        contains('https:'),
      );
      expect(
        problemsOf(
          withSources(
            '  - title: T\n    url: https://x.example\n    extra: 1\n',
          ),
        ).single,
        contains('unknown source field "extra"'),
      );
      expect(
        problemsOf(postSource(extra: 'sources: nope\n')).single,
        contains('must be a list'),
      );
    });
  });

  group('body', () {
    test('a body problem carries the file line after the front matter', () {
      final problems = problemsOf(postSource(body: 'ok\n\n> quote\n'));

      expect(problems.single, startsWith('en/a-post.md:10:'));
    });

    test('an empty body fails; a heading cannot take a page anchor id', () {
      expect(
        problemsOf(postSource(body: '\n')).single,
        contains('body is empty'),
      );
      final post = parsePost(postSource(body: '## Sources\n\ntext\n'));

      expect(post.body.sections.single.id, 'sources-2');
    });

    test('every problem of a file is reported together', () {
      final problems = problemsOf(
        postSource(slug: 'og', body: '### a\n\n> b\n'),
      );

      expect(problems, hasLength(3));
    });
  });
}
