import 'package:flutter_test/flutter_test.dart';
import 'package:mono_fx/core/money/money.dart';

void main() {
  group('money', () {
    setUp(() {
      configureFormatting(locale: 'en_US', precision: PrecisionPref.auto);
    });

    test('crossRate uses USD base', () {
      final rate = crossRate({'USD': 1, 'EUR': 0.92, 'NGN': 1532}, 'USD', 'NGN');
      expect(rate, closeTo(1532, 0.000001));
      final eurNgn = crossRate({'USD': 1, 'EUR': 0.92, 'NGN': 1532}, 'EUR', 'NGN');
      expect(eurNgn, closeTo(1665.2173913043, 0.0001));
    });

    test('decimalsFor handles assets and small values', () {
      expect(decimalsFor('BTC', 1), 8);
      expect(decimalsFor('XAU', 1), 4);
      expect(decimalsFor('JPY', 100), 0);
      expect(decimalsFor('USD', 0.00005), 6);
      expect(decimalsFor('USD', 0.5), 4);
      expect(decimalsFor('USD', 12.3), 2);
    });

    test('evalExpression respects precedence and trailing operator', () {
      expect(evalExpression('10+2×3'), 16);
      expect(evalExpression('100+'), 100);
      expect(evalExpression('1+2−3×4÷2'), -3);
    });

    test('formatInput groups segments', () {
      expect(formatInput('1250.5'), '1,250.5');
      expect(formatInput('1000+2500'), '1,000 + 2,500');
    });

    test('syntheticHistory ends at live rate and is deterministic', () {
      final a = syntheticHistory('USD', 'EUR', 0.921);
      final b = syntheticHistory('USD', 'EUR', 0.921);
      expect(a.length, 7);
      expect(a.last.value, closeTo(0.921, 0.0000001));
      expect(a.map((e) => e.value).toList(), b.map((e) => e.value).toList());
    });
  });
}
