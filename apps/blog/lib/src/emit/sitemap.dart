import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/xml_text.dart';
import 'package:blog/src/site/page_meta.dart';

/// The sitemap (`/sitemap.xml`): every indexable page with its `lastmod` and
/// one `xhtml:link` per language version plus `x-default`, the form Google
/// reads for `hreflang` pairs.
///
/// A post's `lastmod` is its `updated` date, else its date; a home page takes
/// the newest of the posts it lists and has none when it lists no post.
String sitemapXml(PostLibrary library) {
  final buffer = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
      'xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    );
  for (final page in indexablePages(library)) {
    _writeUrl(buffer, page, _lastModified(page, library));
  }
  buffer.writeln('</urlset>');

  return buffer.toString();
}

String? _lastModified(PageMeta page, PostLibrary library) {
  final post = page.post;
  if (post != null) return post.isoModified;
  final posts = library.postsFor(page.locale);
  if (posts.isEmpty) return null;
  final modified = posts.map((post) => post.isoModified).toList()..sort();

  return modified.last;
}

void _writeUrl(StringBuffer buffer, PageMeta page, String? lastModified) {
  buffer
    ..writeln('  <url>')
    ..writeln('    <loc>${xmlEscape(page.canonicalUrl)}</loc>');
  if (lastModified != null) {
    buffer.writeln('    <lastmod>$lastModified</lastmod>');
  }
  for (final MapEntry(key: code, value: url) in page.alternateUrls.entries) {
    buffer.writeln(
      '    <xhtml:link rel="alternate" hreflang="$code" '
      'href="${xmlEscape(url)}"/>',
    );
  }
  buffer
    ..writeln(
      '    <xhtml:link rel="alternate" hreflang="x-default" '
      'href="${xmlEscape(page.defaultUrl)}"/>',
    )
    ..writeln('  </url>');
}
