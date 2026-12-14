/// Shows a weight the Venezuelan way: decimal comma and no useless zeros.
/// 60.0 -> "60", 62.5 -> "62,5", 1.25 -> "1,25".
String formatWeight(double kg) {
  var text = kg.toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  return text.replaceAll('.', ',');
}

/// Parses what the user typed, accepting both "62,5" and "62.5".
/// Returns null if it is not a valid number.
double? parseDecimal(String input) {
  final cleaned = input.trim().replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}
