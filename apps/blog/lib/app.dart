import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/pages/not_found_page.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/routes.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/server.dart';

/// The app's root component: reports every route to the `jaspr build`
/// crawler (see [AppState.preloadState]) and renders the page that matches
/// the current request's path.
class App extends StatefulComponent {
  /// Creates the app over [library], the posts read from `content/`.
  const App({required this.library, super.key});

  /// Every post of every language.
  final PostLibrary library;

  @override
  State<App> createState() => AppState();
}

/// [App]'s state: runs [preloadState] once per request, server-side, before
/// the first build.
class AppState extends State<App> with PreloadStateMixin {
  Map<String, Component Function()> get _routes =>
      buildRoutes(component.library);

  @override
  Future<void> preloadState() async {
    for (final path in _routes.keys) {
      await ServerApp.requestRouteGeneration(path);
    }
  }

  @override
  Component build(BuildContext context) {
    final page = _routes[routeKey(context.url)];
    if (page != null) return page();

    // An unknown path renders the 404 of the language its prefix names.
    final locale = notFoundLocaleFor(context.url);

    return NotFoundPage(library: component.library, locale: locale);
  }
}

/// The language whose 404 page serves [path] (exposed for tests).
BlogLocale notFoundLocaleFor(String path) => siteLanguages.firstWhere(
  (each) =>
      !each.isDefault &&
      (path == '/${each.code}' || path.startsWith('/${each.code}/')),
  orElse: () => siteLanguages.first,
);
