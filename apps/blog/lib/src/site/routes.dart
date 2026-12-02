import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/pages/home_page.dart';
import 'package:blog/src/pages/not_found_page.dart';
import 'package:blog/src/pages/post_page.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/jaspr.dart';

/// Every page of the site as its request path (no trailing slash, see
/// `routeKey`) and the component that renders it.
///
/// A plain map, not `package:jaspr_router`: the reason is the one in
/// `apps/website/lib/app.dart` (every published jaspr_router needs an API
/// newer than this workspace's pinned jaspr 0.23.1), and a static site needs
/// no more than "which page for which URL". The pages follow the content:
/// per language one home page, one 404 page and one page per post.
Map<String, Component Function()> buildRoutes(PostLibrary library) {
  final routes = <String, Component Function()>{};
  for (final locale in siteLanguages) {
    routes[routeKey(homePath(locale))] = () =>
        HomePage(library: library, locale: locale);
    routes[routeKey(notFoundPath(locale))] = () =>
        NotFoundPage(library: library, locale: locale);
    for (final post in library.postsFor(locale)) {
      routes[routeKey(post.path)] = () =>
          PostPage(post: post, library: library);
    }
  }

  return routes;
}
