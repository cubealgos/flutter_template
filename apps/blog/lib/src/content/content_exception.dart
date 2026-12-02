/// Thrown when the content under `content/` is not valid: a post with a
/// missing or malformed front-matter field, a body element outside the
/// allowed subset, a duplicate slug. The build fails with every problem at
/// once, each naming its file (and line where it has one).
class ContentException implements Exception {
  /// Creates an exception for [problems], each already naming its file.
  const ContentException(this.problems);

  /// What is wrong, one entry per problem.
  final List<String> problems;

  @override
  String toString() => 'ContentException:\n  - ${problems.join('\n  - ')}';
}
