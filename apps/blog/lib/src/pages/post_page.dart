// The post page is one component tree; helpers carry its optional parts.
// ignore_for_file: solid_lints/function_lines_of_code
// ignore_for_file: solid_lints/no_magic_number
import 'package:blog/src/components/answer_box.dart';
import 'package:blog/src/components/language_link.dart';
import 'package:blog/src/components/page_frame.dart';
import 'package:blog/src/components/post_body.dart';
import 'package:blog/src/components/post_list.dart';
import 'package:blog/src/components/post_meta_line.dart';
import 'package:blog/src/content/markdown_subset.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site_config.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// How many other posts "More posts" lists.
const int moreCount = 4;

/// One post: the band with date, reading time, the link to the other
/// language and the title; the "In short" box overlapping the band's lower
/// edge; the contents list; the text; the next post and the sources; and
/// further posts.
class PostPage extends StatelessComponent {
  /// Creates the page of [post].
  const PostPage({
    required this.post,
    required this.library,
    super.key,
    this.showSources = printFrontMatterSources,
  });

  /// The post shown.
  final Post post;

  /// Whether the front-matter sources are printed after the text.
  final bool showSources;

  /// Every post, for the translations, the next post and the further posts.
  final PostLibrary library;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(post.locale);
    final page = PageMeta.post(post, library);
    final more = library
        .postsFor(post.locale)
        .where((other) => other.slug != post.slug)
        .take(moreCount)
        .toList();

    return PageFrame(
      page: page,
      library: library,
      content: [
        article([
          header(classes: 'qband', [
            div(classes: 'wrap', [
              PostMetaLine(
                post: post,
                showUpdated: true,
                extra: [
                  for (final other in post.locale.others)
                    if (library.translationsOf(post)[other] case final t?)
                      LanguageLink(target: other, href: t.path),
                ],
              ),
              h1([Component.text(post.heading)]),
            ]),
          ]),
          div(classes: 'wrap', [
            div(classes: 'answer-row', [
              AnswerBox(post: post),
              ..._contents(strings),
            ]),
            div(classes: 'prose answer-body', [
              PostBody(blocks: post.body.blocks),
              ..._next(strings),
              ..._sources(strings),
            ]),
            if (more.isNotEmpty)
              section(
                classes: 'more',
                attributes: const {'aria-labelledby': 'more-posts'},
                [
                  h2(id: 'more-posts', [
                    Component.text(strings.morePostsHeading),
                  ]),
                  PostList(posts: more, headingLevel: 3),
                ],
              ),
          ]),
        ]),
      ],
    );
  }

  List<Component> _contents(BlogStrings strings) {
    final sections = post.body.sections;
    if (sections.isEmpty) return const [];
    Component list() => ol([
      for (final HeadingBlock(:id, :text) in sections)
        li([
          a(href: '#$id', [Component.text(text)]),
        ]),
    ]);

    return [
      nav(
        classes: 'toc toc-wide',
        attributes: {'aria-label': strings.contentsLabel},
        [
          p(classes: 'k', [Component.text(strings.contentsLabel)]),
          list(),
        ],
      ),
      details(classes: 'toc toc-small', [
        summary([Component.text(strings.contentsSummary(sections.length))]),
        list(),
      ]),
    ];
  }

  List<Component> _next(BlogStrings strings) {
    final next = library.nextOf(post);
    if (next == null) return const [];

    return [
      section(classes: 'next', [
        h2(id: 'next-post', [Component.text(strings.nextPostHeading)]),
        p(classes: 'go', [
          a(href: next.path, [Component.text(next.heading)]),
        ]),
        p([Component.text(next.description)]),
      ]),
    ];
  }

  List<Component> _sources(BlogStrings strings) {
    if (!showSources || post.sources.isEmpty) return const [];

    return [
      h2(id: 'sources', [Component.text(strings.sourcesHeading)]),
      ul([
        for (final source in post.sources)
          li([
            a(href: source.url, [Component.text(source.title)]),
            if (source.note case final note?) Component.text(': $note'),
          ]),
      ]),
    ];
  }
}
