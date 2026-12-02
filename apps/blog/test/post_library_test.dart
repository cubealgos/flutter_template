// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity

import 'dart:io';

import 'package:blog/src/content/content_exception.dart';
import 'package:blog/src/content/markdown_subset.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site_config.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';

PostLibrary library(List<String> sources, [List<BlogLocale>? folders]) =>
    PostLibrary.fromPosts([
      for (final (i, source) in sources.indexed)
        parsePost(source, folder: folders?[i] ?? BlogLocale.en),
    ]);

void main() {
  test('posts are sorted newest first, then by slug', () {
    final lib = library([
      postSource(slug: 'b', date: '2026-01-01'),
      postSource(slug: 'c', date: '2026-03-01'),
      postSource(slug: 'a', date: '2026-03-01'),
    ]);

    expect(lib.postsFor(BlogLocale.en).map((p) => p.slug), ['a', 'c', 'b']);
  });

  test('a duplicate slug and a duplicate translation key fail', () {
    expect(
      () => library([postSource(slug: 'x'), postSource(slug: 'x')]),
      throwsA(
        isA<ContentException>().having(
          (e) => e.problems.single,
          'problem',
          contains('the slug "x" is used by another en post'),
        ),
      ),
    );
    expect(
      () => library([
        postSource(slug: 'x', extra: 'translation: k\n'),
        postSource(slug: 'y', extra: 'translation: k\n'),
      ]),
      throwsA(isA<ContentException>()),
    );
  });

  test('a pairing field of another name pairs and rejects duplicates', () {
    Post parseWith(String slug, BlogLocale folder, String value) => Post.parse(
      postSource(slug: slug, lang: folder.code, extra: 'topic: $value\n'),
      folder: folder,
      fileName: '${folder.code}/$slug.md',
      translationField: 'topic',
    );
    final lib = PostLibrary.fromPosts([
      parseWith('en-one', BlogLocale.en, 'k'),
      parseWith('de-eins', BlogLocale.de, 'k'),
    ], translationField: 'topic');

    expect(
      lib
          .translationsOf(lib.bySlug(BlogLocale.en, 'en-one')!)[BlogLocale.de]
          ?.slug,
      'de-eins',
    );
    expect(
      () => PostLibrary.fromPosts([
        parseWith('a', BlogLocale.en, 'k'),
        parseWith('b', BlogLocale.en, 'k'),
      ], translationField: 'topic'),
      throwsA(
        isA<ContentException>().having(
          (e) => e.problems.single,
          'problem',
          contains('topic "k" is used by another en post'),
        ),
      ),
    );
  });

  test('the same slug in two languages is fine', () {
    expect(
      () => library(
        [postSource(slug: 'x'), postSource(slug: 'x', lang: 'de')],
        [BlogLocale.en, BlogLocale.de],
      ),
      returnsNormally,
    );
  });

  test('"next" must name a post of the same language', () {
    expect(
      () => library([postSource(extra: 'next: missing\n')]),
      throwsA(
        isA<ContentException>().having(
          (e) => e.problems.single,
          'problem',
          contains('"next" names "missing"'),
        ),
      ),
    );
    final lib = library([
      postSource(slug: 'a', extra: 'next: b\n'),
      postSource(slug: 'b'),
    ]);

    expect(lib.nextOf(lib.bySlug(BlogLocale.en, 'a')!)?.slug, 'b');
    expect(lib.nextOf(lib.bySlug(BlogLocale.en, 'b')!), isNull);
  });

  test('translations pair by key, across languages only', () {
    final lib = library(
      [
        postSource(slug: 'en-one', extra: 'translation: k\n'),
        postSource(slug: 'de-eins', lang: 'de', extra: 'translation: k\n'),
        postSource(slug: 'alone'),
      ],
      [BlogLocale.en, BlogLocale.de, BlogLocale.en],
    );

    final en = lib.bySlug(BlogLocale.en, 'en-one')!;
    expect(lib.translationsOf(en)[BlogLocale.de]?.slug, 'de-eins');
    expect(lib.translationsOf(lib.bySlug(BlogLocale.en, 'alone')!), isEmpty);
  });

  group('load', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('blog_content_'));
    tearDown(() => dir.deleteSync(recursive: true));

    void write(String lang, String name, String content) {
      File(p.join(dir.path, lang, name))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }

    test('names the file of every invalid post and a missing folder', () {
      write('en', 'bad.md', postSource(body: '> quote\n'));

      expect(
        () => PostLibrary.load(dir.path),
        throwsA(
          isA<ContentException>().having(
            (e) => e.problems.join('\n'),
            'problems',
            allOf(
              contains('en/bad.md:'),
              contains('de'),
              contains('folder is missing'),
            ),
          ),
        ),
      );
    });

    test('a configured ignore field passes through load', () {
      write('en', 'a.md', postSource(extra: 'topic: x\n'));
      write(
        'de',
        'b.md',
        postSource(lang: 'de', slug: 'b', extra: 'topic: y\n'),
      );

      expect(
        () => PostLibrary.load(dir.path),
        throwsA(isA<ContentException>()),
      );
      expect(
        PostLibrary.load(dir.path, ignoredFields: {'topic'}).all,
        hasLength(2),
      );
    });
  });

  test('the shipped placeholder posts load and use every allowed element', () {
    final lib = PostLibrary.load(contentDirectory);

    for (final locale in siteLanguages) {
      expect(lib.postsFor(locale), hasLength(3), reason: locale.code);
    }
    for (final post in lib.all) {
      final kinds = post.body.blocks.map((b) => b.runtimeType).toSet();
      expect(
        kinds,
        containsAll([HeadingBlock, ParagraphBlock, ListBlock, CodeBlock]),
        reason: post.fileName,
      );
      final inlines = [
        for (final b in post.body.blocks.whereType<ParagraphBlock>())
          ...b.children,
        for (final b in post.body.blocks.whereType<ListBlock>())
          for (final item in b.items) ...item,
      ].map((i) => i.runtimeType).toSet();
      expect(
        inlines,
        containsAll([CodeInline, StrongInline, LinkInline]),
        reason: post.fileName,
      );
      expect(post.sources, isNotEmpty);
      expect(lib.nextOf(post), isNotNull);
      expect(lib.translationsOf(post), isNotEmpty);
      expect(
        post.body.blocks.whereType<CodeBlock>().any(
          (c) => c.lines.any((l) => l.length > 99),
        ),
        isTrue,
        reason: '${post.fileName} has a code line over 99 characters',
      );
    }
  });
}
