// A command-line tool: it prints what it wrote.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/emit/atom_feed.dart';
import 'package:blog/src/emit/robots.dart';
import 'package:blog/src/emit/share_card.dart';
import 'package:blog/src/emit/share_card_png.dart';
import 'package:blog/src/emit/sitemap.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:path/path.dart' as p;

/// Writes the files a crawler or a link preview fetches that are not pages
/// into `web/`, from `content/`: `sitemap.xml`, `robots.txt`, one Atom feed
/// per language, and a share card per post and per language home: the SVG
/// and the 1200 x 630 PNG the page metadata points at.
///
/// Run from `apps/blog` (`melos run blog:emit`, and by `blog:build` and
/// `blog:serve`). The output is gitignored; Jaspr copies `web/` into the
/// static build. Exits 1 and prints every problem when `content/` is invalid.
///
/// The PNGs are drawn by headless Chrome or Chromium (`CHROME`, or the first of
/// `google-chrome`, `chromium` on `PATH`) from the self-hosted fonts in
/// `web/fonts/`; the step exits 1 when no browser is found.
Future<void> main() async {
  final PostLibrary library;
  try {
    library = PostLibrary.load(contentDirectory);
  } on Object catch (error) {
    stderr.writeln('emit_static: $error');
    exit(1);
  }
  final theme = ShareCardTheme.fromTokensCss(
    File(p.join('web', 'tokens.g.css')).readAsStringSync(),
  );

  _write('sitemap.xml', sitemapXml(library));
  _write('robots.txt', robotsTxt());
  for (final locale in siteLanguages) {
    _write(feedPath(locale).substring(1), atomFeedXml(library, locale));
    _write(siteCardPath(locale).substring(1), siteCardSvg(locale, theme));
  }
  for (final post in library.all) {
    _write(
      shareCardPath(post.locale, post.slug).substring(1),
      shareCardSvg(post, theme),
    );
  }

  final browser = CardBrowser.find();
  if (browser == null) {
    stderr.writeln(
      'emit_static: no Chrome or Chromium found for the PNG share cards; '
      'set CHROME to its executable.',
    );
    exit(1);
  }
  try {
    final written = await writeShareCardPngs(
      library: library,
      theme: theme,
      webDirectory: Directory('web'),
      render: browser.render,
    );
    for (final path in written) {
      print('emit_static: wrote web$path');
    }
  } on CardRenderException catch (error) {
    stderr.writeln('emit_static: $error');
    exit(1);
  }
}

void _write(String relativePath, String content) {
  final file = File(p.join('web', relativePath));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
  print('emit_static: wrote web/$relativePath');
}
