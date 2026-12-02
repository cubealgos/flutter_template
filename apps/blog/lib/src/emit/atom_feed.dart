import 'package:blog/src/content/post.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/xml_text.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/site_paths.dart';

/// The Atom 1.0 feed of [locale] (`/feed.xml`, `/de/feed.xml`): every post of
/// that language, newest first, with its title, link, dates and summary.
///
/// The `id` of the feed and of each entry is its absolute address, which
/// never changes for a post; `updated` is the post's `updated` date, else its
/// date, at 00:00 UTC.
String atomFeedXml(PostLibrary library, BlogLocale locale) {
  final posts = library.postsFor(locale);
  final updated = posts.isEmpty
      ? DateTime.utc(1970)
      : posts.map((post) => post.updated ?? post.date).reduce(_later);
  final strings = BlogStrings.of(locale);
  final home = xmlEscape(absoluteUrl(homePath(locale)));
  final buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<feed xmlns="http://www.w3.org/2005/Atom" xml:lang="${locale.code}">',
    )
    ..writeln('  <id>$home</id>')
    ..writeln('  <title>${xmlEscape(strings.feedTitle)}</title>')
    ..writeln('  <subtitle>${xmlEscape(strings.homeDescription)}</subtitle>')
    ..writeln('  <updated>${_timestamp(updated)}</updated>')
    ..writeln('  <link rel="alternate" type="text/html" href="$home"/>')
    ..writeln(
      '  <link rel="self" type="application/atom+xml" '
      'href="${xmlEscape(absoluteUrl(feedPath(locale)))}"/>',
    );
  for (final post in posts) {
    _writeEntry(buffer, post);
  }
  buffer.writeln('</feed>');

  return buffer.toString();
}

DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

void _writeEntry(StringBuffer buffer, Post post) {
  final url = xmlEscape(absoluteUrl(post.path));
  buffer
    ..writeln('  <entry>')
    ..writeln('    <id>$url</id>')
    ..writeln('    <title>${xmlEscape(post.title)}</title>')
    ..writeln('    <link rel="alternate" type="text/html" href="$url"/>')
    ..writeln('    <published>${_timestamp(post.date)}</published>')
    ..writeln('    <updated>${_timestamp(post.updated ?? post.date)}</updated>')
    ..writeln('    <summary>${xmlEscape(post.description)}</summary>')
    ..writeln('  </entry>');
}

String _timestamp(DateTime date) =>
    '${date.toUtc().toIso8601String().split('.').first}Z';
