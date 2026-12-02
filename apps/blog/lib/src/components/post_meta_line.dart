import 'package:blog/src/components/dated_time.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The date and reading time of [post], the way a list entry and the answer
/// box write them: `1 December 2026 · 7 min read`. [extra] components follow
/// after a further separator (the language link on a post's band).
class PostMetaLine extends StatelessComponent {
  /// Creates the line for [post].
  const PostMetaLine({
    required this.post,
    super.key,
    this.classes = 'meta mono',
    this.showUpdated = false,
    this.extra = const [],
  });

  /// The post described.
  final Post post;

  /// The CSS classes of the paragraph.
  final String classes;

  /// Whether the `updated` date, when the post has one, is named too.
  final bool showUpdated;

  /// Components that follow the reading time, each after a separator.
  final List<Component> extra;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(post.locale);
    final updated = post.updated;

    return p(classes: classes, [
      DatedTime(date: post.date, locale: post.locale),
      Component.text(' · ${strings.readingTime(post.readingMinutes)}'),
      if (showUpdated && updated != null)
        Component.text(' · ${strings.updatedOn(updated, post.locale)}'),
      for (final component in extra) ...[
        const Component.text(' · '),
        component,
      ],
    ]);
  }
}
