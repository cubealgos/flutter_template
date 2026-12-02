// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity

import 'package:blog/src/content/post.dart';
import 'package:blog/src/site/blog_locale.dart';

/// The source of a valid post file; [extra] adds front-matter lines and
/// [body] replaces the default body.
String postSource({
  String slug = 'a-post',
  String lang = 'en',
  String date = '2026-12-01',
  String extra = '',
  String body = 'A paragraph.\n\n## First\n\nText.\n',
  String description = 'A short description.',
}) =>
    '---\n'
    'title: A title\n'
    'description: $description\n'
    'slug: $slug\n'
    'lang: $lang\n'
    'date: $date\n'
    '$extra'
    '---\n'
    '$body';

/// Parses [source] as a post of the folder [folder].
Post parsePost(
  String source, {
  BlogLocale folder = BlogLocale.en,
  Set<String> ignored = const {},
}) => Post.parse(
  source,
  folder: folder,
  fileName: '${folder.code}/a-post.md',
  ignoredFields: ignored,
);
