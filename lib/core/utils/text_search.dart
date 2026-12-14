/// Lowercases and removes accents so "Jalon" finds "Jalón" and
/// "biceps" finds "Bíceps". Users often type without accents.
String normalizeForSearch(String text) {
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  final lower = text.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(accents[char] ?? char);
  }
  return buffer.toString();
}

/// True if every word typed by the user appears in [text], in any order:
/// "press banca" matches "Press de banca".
bool matchesSearch(String text, String query) {
  final normalizedText = normalizeForSearch(text);
  return normalizeForSearch(query)
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .every(normalizedText.contains);
}
