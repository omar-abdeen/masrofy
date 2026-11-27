import 'package:flutter_test/flutter_test.dart';
import 'package:masrofy/core/utils/amount_parser.dart';

void main() {
  test('parses plain and grouped western numbers', () {
    expect(parseAmount('42'), 42);
    expect(parseAmount('  1,250.50  '), 1250.50);
    expect(parseAmount('1 250'), 1250);
  });

  test('parses Arabic and Persian digits and separators', () {
    expect(parseAmount('١٢٣'), 123);
    expect(parseAmount('۱۰۰'), 100);
    expect(parseAmount('1٬234٫5'), 1234.5);
    expect(parseAmount('١٢٫٥٠'), 12.5);
  });

  test('rejects empty, non-numeric, and non-finite input', () {
    expect(parseAmount(''), isNull);
    expect(parseAmount('   '), isNull);
    expect(parseAmount('abc'), isNull);
    expect(parseAmount('12a'), isNull);
    expect(parseAmount('Infinity'), isNull);
  });
}
