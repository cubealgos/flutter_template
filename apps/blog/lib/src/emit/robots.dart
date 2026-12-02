import 'package:blog/src/site/site_paths.dart';

/// `robots.txt`: everything may be crawled, and the sitemap is named.
String robotsTxt() =>
    'User-agent: *\n'
    'Allow: /\n'
    '\n'
    'Sitemap: ${absoluteUrl('/sitemap.xml')}\n';
