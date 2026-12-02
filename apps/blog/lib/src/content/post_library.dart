import 'dart:io';

import 'package:blog/src/content/content_exception.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site_config.dart';
import 'package:path/path.dart' as p;

/// Every post of every configured language, validated as a set.
///
/// Built once per build from `content/` ([PostLibrary.load]) or, in tests,
/// from parsed posts ([PostLibrary.fromPosts]).
class PostLibrary {
  PostLibrary._(this._posts);

  /// Reads every `content/<code>/*.md` under [contentDir] and validates the
  /// set. Throws a [ContentException] naming every problem.
  factory PostLibrary.load(
    String contentDir, {
    Set<String> ignoredFields = ignoredFrontMatterFields,
    String translationField = translationFrontMatterField,
  }) {
    final problems = <String>[];
    final posts = <Post>[];
    for (final locale in siteLanguages) {
      final dir = Directory(p.join(contentDir, locale.code));
      if (!dir.existsSync()) {
        problems.add('${dir.path}: the folder is missing');
        continue;
      }
      final files =
          dir
              .listSync()
              .whereType<File>()
              .where((file) => p.extension(file.path) == '.md')
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final name = p.join(locale.code, p.basename(file.path));
        try {
          posts.add(
            Post.parse(
              file.readAsStringSync(),
              folder: locale,
              fileName: name,
              ignoredFields: ignoredFields,
              translationField: translationField,
            ),
          );
        } on ContentException catch (e) {
          problems.addAll(e.problems);
        }
      }
    }
    problems.addAll(_validate(posts, translationField));
    if (problems.isNotEmpty) throw ContentException(problems);

    return PostLibrary._(_sorted(posts));
  }

  /// A library of [posts], validated like [PostLibrary.load].
  factory PostLibrary.fromPosts(
    List<Post> posts, {
    String translationField = translationFrontMatterField,
  }) {
    final problems = _validate(posts, translationField);
    if (problems.isNotEmpty) throw ContentException(problems);

    return PostLibrary._(_sorted(posts));
  }

  final List<Post> _posts;

  /// Every post of every language, newest first.
  List<Post> get all => List.unmodifiable(_posts);

  static List<Post> _sorted(List<Post> posts) => List.of(posts)
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);

      return byDate != 0 ? byDate : a.slug.compareTo(b.slug);
    });

  static List<String> _validate(List<Post> posts, String translationField) {
    final problems = <String>[];
    final slugs = <String>{};
    final translations = <String>{};
    for (final post in posts) {
      if (!slugs.add('${post.locale.code}/${post.slug}')) {
        problems.add(
          '${post.fileName}: the slug "${post.slug}" is used by another '
          '${post.locale.code} post',
        );
      }
      final key = post.translationKey;
      if (key != null && !translations.add('${post.locale.code}/$key')) {
        problems.add(
          '${post.fileName}: $translationField "$key" is used by another '
          '${post.locale.code} post',
        );
      }
    }
    for (final post in posts) {
      final next = post.nextSlug;
      if (next != null && !slugs.contains('${post.locale.code}/$next')) {
        problems.add(
          '${post.fileName}: "next" names "$next", which is not a '
          '${post.locale.code} post',
        );
      }
    }

    return problems;
  }

  /// The posts of [locale], newest first.
  List<Post> postsFor(BlogLocale locale) =>
      _posts.where((post) => post.locale == locale).toList();

  /// The post [slug] of [locale], or `null`.
  Post? bySlug(BlogLocale locale, String slug) {
    for (final post in _posts) {
      if (post.locale == locale && post.slug == slug) return post;
    }

    return null;
  }

  /// The post [post] says to read next, or `null`.
  Post? nextOf(Post post) {
    final slug = post.nextSlug;

    return slug == null ? null : bySlug(post.locale, slug);
  }

  /// The other language versions of [post], by language: the posts that share
  /// its translation key. Empty when it has no key or no translation.
  Map<BlogLocale, Post> translationsOf(Post post) {
    final key = post.translationKey;
    if (key == null) return const {};

    return {
      for (final other in _posts)
        if (other.locale != post.locale && other.translationKey == key)
          other.locale: other,
    };
  }
}
