import 'package:blog/src/content/markdown_subset.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Renders the blocks of a parsed post body as Jaspr components.
///
/// The parsed model is walked, never turned into an HTML string: text is
/// always escaped, and an element the parser did not allow cannot appear.
class PostBody extends StatelessComponent {
  /// Renders [blocks].
  const PostBody({required this.blocks, super.key});

  /// The blocks of the body.
  final List<Block> blocks;

  @override
  Component build(BuildContext context) =>
      Component.fragment([for (final block in blocks) _block(block)]);
}

Component _block(Block block) => switch (block) {
  HeadingBlock(:final id, :final text) => h2(id: id, [Component.text(text)]),
  ParagraphBlock(:final children) => p(inlines(children)),
  ListBlock(:final items) => ul([for (final item in items) li(inlines(item))]),
  CodeBlock(:final lines, :final language) => pre([
    Component.element(
      tag: 'code',
      attributes: language == null ? null : {'data-language': language},
      children: [
        for (final line in lines) span(classes: 'ln', [Component.text(line)]),
      ],
    ),
  ]),
};

/// Renders [children] as inline components.
List<Component> inlines(List<Inline> children) => [
  for (final inline in children)
    switch (inline) {
      TextInline(:final text) => Component.text(text),
      CodeInline(:final code) => Component.element(
        tag: 'code',
        children: [Component.text(code)],
      ),
      StrongInline(:final children) => strong(inlines(children)),
      LinkInline(:final children, :final url) => a(
        href: url,
        inlines(children),
      ),
    },
];
