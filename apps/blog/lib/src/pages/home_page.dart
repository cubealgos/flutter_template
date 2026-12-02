// The `+ 1` and `skip(1)` split the newest post from the rest.
// ignore_for_file: solid_lints/no_magic_number
import 'package:blog/src/components/answer_box.dart';
import 'package:blog/src/components/page_frame.dart';
import 'package:blog/src/components/post_list.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The home page: the newest post in the same band-and-box form as a post
/// page, then the rest as a list with date, reading time and description.
class HomePage extends StatelessComponent {
  /// Creates the home page of [locale].
  const HomePage({required this.library, required this.locale, super.key});

  /// Every post.
  final PostLibrary library;

  /// The page's language.
  final BlogLocale locale;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(locale);
    final posts = library.postsFor(locale);
    final lead = posts.firstOrNull;
    final rest = posts.skip(1).toList();

    return PageFrame(
      page: PageMeta.home(locale),
      library: library,
      content: [
        div(classes: 'home-band', [
          div(classes: 'wrap', [
            h1([Component.text(strings.homeLabel(posts.length))]),
            if (lead != null) ...[
              p(classes: 'lead-q', [
                a(href: lead.path, [Component.text(lead.heading)]),
              ]),
              AnswerBox(post: lead, withFacts: true),
            ],
          ]),
        ]),
        if (rest.isNotEmpty)
          div(classes: 'wrap home-list', [
            PostList(posts: rest, headingLevel: 2),
          ]),
      ],
    );
  }
}
