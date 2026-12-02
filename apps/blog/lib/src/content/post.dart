// Post.parse and the sources check are sequences of independent field checks;
// PostSource is the small type next to Post.
// ignore_for_file: solid_lints/cyclomatic_complexity
// ignore_for_file: solid_lints/prefer_match_file_name
// ignore_for_file: solid_lints/no_magic_number
import 'package:blog/src/content/content_exception.dart';
import 'package:blog/src/content/markdown_subset.dart';
import 'package:blog/src/site/blog_locale.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:yaml/yaml.dart';

/// Words per minute the reading time is computed at.
const int wordsPerMinute = 200;

/// The longest meta description a post may carry, in characters.
const int maxDescriptionLength = 155;

/// The length of `YYYY-MM-DD`.
const int _isoDate = 10;

/// The front-matter fields the blog itself reads, besides the one that pairs
/// translations (`translationField`). Any other field fails the build unless
/// `ignoredFrontMatterFields` lists it.
const Set<String> frontMatterFields = {
  'title',
  'description',
  'slug',
  'lang',
  'date',
  'updated',
  'next',
  'sources',
};

/// The anchor ids the post page uses itself; no heading may take them.
const Set<String> pageAnchorIds = {'next-post', 'sources', 'more-posts'};

final RegExp _slugPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// One source a post cites.
class PostSource {
  /// Creates a source.
  const PostSource({required this.title, required this.url, this.note});

  /// What the source is called.
  final String title;

  /// Where it is, an `https:` address.
  final String url;

  /// What the post takes from it, or `null`.
  final String? note;
}

/// One post in one language: the front matter and the parsed Markdown body.
class Post {
  Post._({
    required this.locale,
    required this.slug,
    required this.title,
    required this.heading,
    required this.description,
    required this.date,
    required this.updated,
    required this.translationKey,
    required this.nextSlug,
    required this.sources,
    required this.body,
    required this.fileName,
  });

  /// Parses [source], the text of the file [fileName] under
  /// `content/<[folder] code>/`.
  ///
  /// The file starts with a `---` line, a YAML mapping and a closing `---`
  /// line, then the Markdown body. Throws a [ContentException] naming every
  /// problem found, each with the file and, where it has one, the line.
  factory Post.parse(
    String source, {
    required BlogLocale folder,
    required String fileName,
    Set<String> ignoredFields = ignoredFrontMatterFields,
    String translationField = translationFrontMatterField,
  }) {
    final problems = <String>[];
    final text = source.replaceAll('\r\n', '\n');
    final match = RegExp(r'^---\n([\s\S]*?)\n---[ \t]*(?:\n|$)')
        .firstMatch(text);
    if (match == null) {
      throw ContentException([
        '$fileName:1: the file must start with a "---" front matter block',
      ]);
    }
    final bodyLine = '\n'.allMatches(match.group(0) ?? '').length + 1;
    final fields = _Fields.read(
      match.group(1) ?? '',
      fileName,
      problems,
      ignoredFields,
      translationField,
    );
    if (!fields.readable) throw ContentException(problems);
    final slug = fields.slug();
    final title = fields.text('title');
    final description = fields.description();
    final lang = fields.lang(folder);
    final date = fields.date('date');
    final updated = fields.optionalDate('updated');
    if (date != null && updated != null && updated.isBefore(date)) {
      problems.add(
        '$fileName:${fields.line('updated')}: "updated" is before "date"',
      );
    }
    final translation = fields.optionalIdentifier(translationField);
    final next = fields.optionalIdentifier('next');
    final sources = fields.sources();
    if (next != null && next == slug) {
      problems.add(
        '$fileName:${fields.line('next')}: "next" names the post itself',
      );
    }

    final body = ParsedBody.parse(
      text.substring(match.end),
      fileName: fileName,
      firstLine: bodyLine,
      reservedIds: pageAnchorIds,
    );
    problems.addAll(body.problems);
    if (body.plainText.trim().isEmpty && body.problems.isEmpty) {
      problems.add('$fileName:$bodyLine: the post body is empty');
    }
    if (problems.isNotEmpty || date == null || lang == null) {
      throw ContentException(problems);
    }

    return Post._(
      locale: lang,
      slug: slug,
      title: title,
      heading: body.heading ?? title,
      description: description,
      date: date,
      updated: updated,
      translationKey: translation,
      nextSlug: next,
      sources: sources,
      body: body,
      fileName: fileName,
    );
  }

  /// The language this post is written in.
  final BlogLocale locale;

  /// The URL segment of the post in [locale].
  final String slug;

  /// The post's title: the document title, `og:title`, the feed title and the
  /// structured data's headline.
  final String title;

  /// The heading readers see: the body's opening `# ` heading, or [title]
  /// when the body has none. The page's `h1`, the entry in lists and in the
  /// "next" box, and the share card's text.
  final String heading;

  /// One sentence of at most [maxDescriptionLength] characters: the "In
  /// short" box, the meta description and the feed summary.
  final String description;

  /// The publication date (UTC midnight).
  final DateTime date;

  /// The date of the last substantial change, or `null`.
  final DateTime? updated;

  /// The value of the `translationField` front-matter field, or `null`:
  /// posts of two languages with the same value are each other's `hreflang`
  /// alternate.
  final String? translationKey;

  /// The slug, in this post's language, of the post to read next, or `null`.
  final String? nextSlug;

  /// The sources the post cites.
  final List<PostSource> sources;

  /// The parsed Markdown body.
  final ParsedBody body;

  /// The file the post was read from, relative to `content/`.
  final String fileName;

  /// The path of the post page.
  String get path => postPath(locale, slug);

  /// The reading time in whole minutes, at least one.
  int get readingMinutes {
    final words = body.plainText
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final minutes = (words / wordsPerMinute).ceil();

    return minutes < 1 ? 1 : minutes;
  }

  /// The publication date as `YYYY-MM-DD`.
  String get isoDate => _iso(date);

  /// The date of the last change as `YYYY-MM-DD`: [updated], else [date].
  String get isoModified => _iso(updated ?? date);

  static String _iso(DateTime date) =>
      date.toIso8601String().substring(0, _isoDate);
}

/// Reads and checks the fields of one front-matter mapping, collecting every
/// problem instead of stopping at the first.
class _Fields {
  _Fields._(this._map, this._fileName, this._problems, {this.readable = true});

  factory _Fields.read(
    String yamlText,
    String fileName,
    List<String> problems,
    Set<String> ignored,
    String translationField,
  ) {
    final Object? parsed;
    try {
      parsed = loadYaml(yamlText);
    } on YamlException catch (e) {
      final line = (e.span?.start.line ?? 0) + 2;
      problems.add(
        '$fileName:$line: front matter is not valid YAML: ${e.message}',
      );

      return _Fields._(YamlMap(), fileName, problems, readable: false);
    }
    if (parsed is! YamlMap) {
      problems.add('$fileName:2: front matter must be a mapping');

      return _Fields._(YamlMap(), fileName, problems, readable: false);
    }
    final fields = _Fields._(parsed, fileName, problems);
    for (final key in parsed.nodes.keys) {
      final name = '${(key as YamlNode).value}';
      if (!frontMatterFields.contains(name) &&
          name != translationField &&
          !ignored.contains(name)) {
        problems.add(
          '$fileName:${fields.line(name)}: unknown front matter field "$name"',
        );
      }
    }

    return fields;
  }

  /// Whether the front matter was valid YAML mapping; when not, the one
  /// problem is reported alone, not followed by a missing field per key.
  final bool readable;

  final YamlMap _map;
  final String _fileName;
  final List<String> _problems;

  /// The file line of [key]'s entry (the front matter starts on line 2), or
  /// line 1 when the key is absent.
  int line(String key) {
    for (final entry in _map.nodes.entries) {
      if ('${(entry.key as YamlNode).value}' == key) {
        return (entry.value.span.start.line) + 2;
      }
    }

    return 1;
  }

  void _problem(String key, String message) =>
      _problems.add('$_fileName:${line(key)}: $message');

  Object? _value(String key) => _map[key];

  /// A required, non-empty text field; `''` after reporting when it is not.
  String text(String key) {
    final value = _value(key);
    if (value == null) {
      _problems.add('$_fileName:1: front matter "$key" is missing');

      return '';
    }
    if (value is! String || value.trim().isEmpty) {
      _problem(key, 'front matter "$key" must be non-empty text');

      return '';
    }

    return value.trim();
  }

  String description() {
    final value = text('description');
    if (value.runes.length > maxDescriptionLength) {
      _problem(
        'description',
        'description is ${value.runes.length} characters, '
            'at most $maxDescriptionLength are allowed',
      );
    }

    return value;
  }

  String _identifier(String key, String value) {
    if (value.isNotEmpty && !_slugPattern.hasMatch(value)) {
      _problem(
        key,
        '$key "$value" must be lowercase letters, digits and single hyphens',
      );
    }

    return value;
  }

  String slug() {
    final value = _identifier('slug', text('slug'));
    if (reservedSlugs.contains(value)) {
      _problem('slug', 'slug "$value" is reserved for a route or a folder');
    }

    return value;
  }

  String? optionalIdentifier(String key) =>
      _value(key) == null ? null : _identifier(key, text(key));

  BlogLocale? lang(BlogLocale folder) {
    final value = text('lang');
    if (value.isEmpty) return null;
    final locale = BlogLocale.fromCode(value);
    if (locale == null || !siteLanguages.contains(locale)) {
      _problem(
        'lang',
        'lang "$value" is not a configured language '
            '(${siteLanguages.map((l) => l.code).join(', ')})',
      );

      return null;
    }
    if (locale != folder) {
      _problem(
        'lang',
        'lang "$value" does not match the folder content/${folder.code}/',
      );

      return null;
    }

    return locale;
  }

  DateTime? date(String key) => _parseDate(key, text(key));

  DateTime? optionalDate(String key) =>
      _value(key) == null ? null : _parseDate(key, text(key));

  DateTime? _parseDate(String key, String value) {
    if (value.isEmpty) return null;
    final parsed = _datePattern.hasMatch(value)
        ? DateTime.tryParse('${value}T00:00:00Z')
        : null;
    if (parsed == null ||
        parsed.toIso8601String().substring(0, _isoDate) != value) {
      _problem(key, '$key "$value" must be a real calendar date, YYYY-MM-DD');

      return null;
    }

    return parsed;
  }

  List<PostSource> sources() {
    final value = _value('sources');
    if (value == null) return const [];
    if (value is! YamlList) {
      _problem('sources', 'front matter "sources" must be a list');

      return const [];
    }
    final out = <PostSource>[];
    for (final node in value.nodes) {
      final at = node.span.start.line + 2;
      final item = node.value;
      if (item is! YamlMap) {
        _problems.add(
          '$_fileName:$at: a source needs "title" and "url" '
          '(and may have "note")',
        );
        continue;
      }
      final extra = item.keys.where(
        (key) => !const {'title', 'url', 'note'}.contains(key),
      );
      if (extra.isNotEmpty) {
        _problems.add('$_fileName:$at: unknown source field "${extra.first}"');
      }
      final title = item['title'];
      final url = item['url'];
      final note = item['note'];
      final before = _problems.length;
      if (title is! String || title.trim().isEmpty) {
        _problems.add('$_fileName:$at: a source needs a "title"');
      }
      if (url is! String || !url.startsWith('https://') || url.contains(' ')) {
        _problems.add(
          '$_fileName:$at: a source "url" must be an https: address',
        );
      }
      if (note != null && (note is! String || note.trim().isEmpty)) {
        _problems.add('$_fileName:$at: a source "note" must be text');
      }
      if (_problems.length == before && title is String && url is String) {
        out.add(
          PostSource(
            title: title.trim(),
            url: url,
            note: note is String ? note.trim() : null,
          ),
        );
      }
    }

    return out;
  }
}
