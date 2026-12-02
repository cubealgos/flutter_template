import 'package:blog/src/site/blog_locale.dart';

const List<String> _enMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _deMonths = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

/// [date] as the reader's language writes it: `1 December 2026` in English,
/// `1. Dezember 2026` in German.
String formatDate(DateTime date, BlogLocale locale) {
  return switch (locale) {
    BlogLocale.en => '${date.day} ${_enMonths[date.month - 1]} ${date.year}',
    BlogLocale.de => '${date.day}. ${_deMonths[date.month - 1]} ${date.year}',
  };
}
