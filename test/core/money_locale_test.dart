import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'package:mono_fx/core/money/money.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('de_DE');
    Intl.defaultLocale = 'en_US';
  });

  test('formatter works with initialized locale data', () {
    configureFormatting(locale: 'en_US', precision: PrecisionPref.d2);
    expect(formatValue(1234.5, 'USD'), contains('1,234.50'));

    configureFormatting(locale: 'de_DE', precision: PrecisionPref.d2);
    expect(formatValue(1234.5, 'USD'), contains('1.234,50'));
    expect(formatRate(0.001234), isNotEmpty);

    configureFormatting(locale: 'en_US', precision: PrecisionPref.auto);
  });
}
