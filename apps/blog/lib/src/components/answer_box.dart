import 'package:blog/src/components/post_meta_line.dart';
import 'package:blog/src/content/post.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The "In short" box: [post]'s description set on a raised surface under a
/// band, with a cut corner and an accent rule on top. On the home page it
/// also carries the date and reading time ([withFacts]).
class AnswerBox extends StatelessComponent {
  /// Creates the box of [post].
  const AnswerBox({required this.post, super.key, this.withFacts = false});

  /// The post whose description is shown.
  final Post post;

  /// Whether the date and reading time follow the description.
  final bool withFacts;

  @override
  Component build(BuildContext context) {
    final strings = BlogStrings.of(post.locale);

    return section(
      classes: 'answer',
      attributes: {'aria-label': strings.inShort},
      [
        p(classes: 'k', [Component.text(strings.inShort)]),
        p(classes: 'a', [Component.text(post.description)]),
        if (withFacts) PostMetaLine(post: post, classes: 'facts mono'),
      ],
    );
  }
}
