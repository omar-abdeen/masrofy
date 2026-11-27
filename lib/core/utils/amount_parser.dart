/// Parses numeric input from the expense, income, debt, and goal forms.
///
/// Accepts Arabic and Persian digits, Arabic decimal/thousands separators,
/// and comma or whitespace thousands separators.
double? parseAmount(String input) {
  var normalized = input
      .trim()
      .replaceAll(',', '')
      .replaceAll('٬', '')
      .replaceAll('٫', '.')
      .replaceAll(RegExp(r'[\s\u00a0\u202f]'), '');

  for (var digit = 0; digit <= 9; digit++) {
    normalized = normalized
        .replaceAll(String.fromCharCode(0x0660 + digit), '$digit')
        .replaceAll(String.fromCharCode(0x06f0 + digit), '$digit');
  }

  final amount = double.tryParse(normalized);
  return amount != null && amount.isFinite ? amount : null;
}
