/// The entrypoint for the **server** environment, the only one this site
/// has: `mode: static` (see pubspec.yaml's `jaspr:` key) pre-renders every
/// route of `lib/src/site/routes.dart` to a static HTML file at `jaspr build`
/// time; nothing here ships to the browser.
///
// Excluded from dartdoc entirely — see dartdoc_options.yaml's own comment.
library;

import 'package:blog/app.dart';
// This file is generated automatically by Jaspr, do not remove or edit.
import 'package:blog/main.server.options.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/server.dart';

/// Reads the posts from `content/` (the build fails, naming every problem,
/// when one is invalid) and runs the app in the pre-rendering environment.
///
/// Each page layers its own `<title>`, meta and stylesheet links on top of
/// the document through `SeoHead`; this `Document` supplies only the fallback
/// title.
void main() {
  Jaspr.initializeApp(options: defaultServerOptions);

  final library = PostLibrary.load(contentDirectory);
  runApp(
    Document(
      title: productName,
      // No <base>: a `#anchor` link must stay on its own page.
      base: null,
      body: App(library: library),
    ),
  );
}
