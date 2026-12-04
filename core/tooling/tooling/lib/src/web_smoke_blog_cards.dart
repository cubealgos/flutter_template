// A PNG header is fixed offsets and the signature's bytes, literals by nature.
// ignore_for_file: solid_lints/no_magic_number
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// The share-card width the blog promises, in pixels.
const int blogCardWidth = 1200;

/// The share-card height the blog promises, in pixels.
const int blogCardHeight = 630;

final RegExp _ogImage = RegExp(
  '<meta[^>]*property="og:image"[^>]*content="([^"]+)"',
);

/// What is wrong with the share cards of the built blog at [siteDir]: for
/// every page, the file its `og:image` names must exist in the build output
/// as a [blogCardWidth] x [blogCardHeight] PNG, and the page must carry
/// `og:image:width`/`og:image:height`/`og:image:alt` and the twitter tags
/// for it. Empty when all is well.
List<String> blogCardProblems(String siteDir) {
  final pages = Directory(siteDir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.html'))
      .toList();
  if (pages.isEmpty) return ['no page found in $siteDir'];

  return [
    for (final page in pages)
      ..._pageProblems(p.relative(page.path, from: siteDir), page, siteDir),
  ];
}

List<String> _pageProblems(String name, File page, String siteDir) {
  final html = page.readAsStringSync();
  final url = _ogImage.firstMatch(html)?.group(1);
  if (url == null) return ['$name: no og:image'];

  return [
    if (!url.endsWith('.png')) '$name: og:image $url is no PNG',
    ..._fileProblems(name, url, siteDir),
    for (final needle in [
      'og:image:width" content="$blogCardWidth"',
      'og:image:height" content="$blogCardHeight"',
      'og:image:alt"',
      'twitter:image" content="$url"',
      'twitter:image:alt"',
    ])
      if (!html.contains(needle)) '$name: missing $needle',
  ];
}

List<String> _fileProblems(String name, String url, String siteDir) {
  final file = File(p.join(siteDir, Uri.parse(url).path.substring(1)));
  if (!file.existsSync()) return ['$name: $url is not in the build output'];
  final size = _pngSize(file.readAsBytesSync());
  if (size == (blogCardWidth, blogCardHeight)) return const [];

  final shown = p.relative(file.path, from: siteDir);

  return ['$name: $shown is not a ${blogCardWidth}x$blogCardHeight PNG'];
}

(int, int)? _pngSize(Uint8List bytes) {
  const signature = [137, 80, 78, 71, 13, 10, 26, 10];
  if (bytes.length < 24) return null;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) return null;
  }
  final data = ByteData.sublistView(bytes);

  return (data.getUint32(16), data.getUint32(20));
}
