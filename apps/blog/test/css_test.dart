// Test files group many small cases in one `main`; the literals are the
// expected values.
// ignore_for_file: solid_lints/no_magic_number, solid_lints/avoid_non_null_assertion
// ignore_for_file: solid_lints/avoid_late_keyword, solid_lints/number_of_parameters
// ignore_for_file: solid_lints/function_lines_of_code, solid_lints/cyclomatic_complexity
// ignore_for_file: lines_longer_than_80_chars

import 'dart:io';

import 'package:test/test.dart';

String read(String name) => File('web/$name').readAsStringSync();

final RegExp _declared = RegExp(r'(--[a-z0-9-]+)\s*:');
final RegExp _used = RegExp(r'var\((--[a-z0-9-]+)');

Set<String> declared(String css) => {
  for (final m in _declared.allMatches(css)) m.group(1)!,
};
Set<String> used(String css) => {
  for (final m in _used.allMatches(css)) m.group(1)!,
};

void main() {
  final tokens = read('tokens.g.css');
  final theme = read('theme.css');
  final layout = read('blog.css');

  test('the layout reads only semantic names the theme file declares', () {
    final semantic = declared(theme);

    expect(used(layout).difference(semantic), isEmpty);
  });

  test(
    'the layout names no token, colour literal or font file of the theme',
    () {
      final body = layout.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');

      expect(body, isNot(contains('--color-')));
      expect(body, isNot(contains('--font-family-')));
      expect(body, isNot(contains('--product-')));
      expect(body, isNot(contains('--cut-')));
      expect(RegExp(r'#[0-9a-fA-F]{3,8}\b').hasMatch(body), isFalse);
      expect(RegExp(r'rgba?\(').hasMatch(body), isFalse);
    },
  );

  test('the theme maps onto tokens that the generated file declares', () {
    final fromTokens = used(theme).difference(declared(theme));

    expect(fromTokens, isNotEmpty);
    expect(fromTokens.difference(declared(tokens)), isEmpty);
  });

  test('every property the layout needs is mapped, light and dark follow the tokens', () {
    expect(theme, contains('color-scheme: light dark'));
    expect(
      theme.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), ''),
      isNot(contains('prefers-color-scheme')),
    );
    expect(tokens, contains('@media (prefers-color-scheme: dark)'));
    for (final name in [
      '--bg',
      '--surface',
      '--band',
      '--fg',
      '--muted',
      '--rule',
      '--link',
      '--accent-fill',
      '--font-display',
      '--font-text',
      '--font-mono',
      '--cut',
    ]) {
      expect(declared(theme), contains(name));
    }
  });

  test('no layout rule sets the link colour on the band', () {
    final rules = RegExp(r'([^{}]+)\{([^}]*)\}').allMatches(layout);
    for (final rule in rules) {
      final selector = rule.group(1)!;
      if (selector.contains('qband') || selector.contains('home-band')) {
        expect(rule.group(2), isNot(contains('var(--link)')), reason: selector);
      }
    }
  });

  test('no layout rule sets a style that needs script or another host', () {
    expect(layout, isNot(contains('@import')));
    expect(RegExp(r'url\((?!"?/)').hasMatch(layout), isFalse);
  });
}
