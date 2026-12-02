import 'package:blog/src/components/post_meta_line.dart';
import 'package:blog/src/content/post.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A list of posts as a two-column grid of entries: the title as a link, the
/// description, then the date and reading time. [headingLevel] is the level of
/// each entry's heading, `2` on the home page and `3` under "More posts".
class PostList extends StatelessComponent {
  /// Creates the list of [posts].
  const PostList({required this.posts, required this.headingLevel, super.key});

  /// The posts listed, in order.
  final List<Post> posts;

  /// The heading level of the entries, `2` or `3`.
  final int headingLevel;

  @override
  Component build(BuildContext context) {
    return ul(classes: 'qlist', [
      for (final post in posts)
        li([
          Component.element(
            tag: 'h$headingLevel',
            children: [
              a(href: post.path, [Component.text(post.heading)]),
            ],
          ),
          p(classes: 'a', [Component.text(post.description)]),
          PostMetaLine(post: post),
        ]),
    ]);
  }
}
