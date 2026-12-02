const Map<String, String> _entities = {
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
};

/// [text] escaped for an XML text node or a double-quoted attribute.
String xmlEscape(String text) => text.replaceAllMapped(
  RegExp('[&<>"]'),
  (match) => _entities[match.group(0)] ?? '',
);
