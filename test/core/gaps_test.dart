import 'package:flutter_test/flutter_test.dart';
import 'package:mono_fx/core/ledger/ledger.dart';
import 'package:mono_fx/core/models/alert.dart';
import 'package:mono_fx/core/models/conversion_entry.dart';

void main() {
  test('alert copyWith updates fields and rearm', () {
    const a = RateAlert(id: 'a1', from: 'USD', to: 'EUR', target: 0.9, dir: AlertDirection.above, ts: 1, done: true);
    final b = a.copyWith(done: false, target: 0.95);
    expect(b.done, false);
    expect(b.target, 0.95);
    expect(b.from, 'USD');
  });

  test('deepLinkForEntry contains convert params', () {
    final e = ConversionEntry(id: 'e1', ts: 1, raw: '1000', from: 'USD', to: 'NGN', rate: 1600, result: 1600000, feePct: null);
    final link = deepLinkForEntry(e);
    expect(link, contains('monofx://convert?'));
    expect(link, contains('from=USD'));
    expect(link, contains('to=NGN'));
    expect(link, contains('amount=1000'));
  });
}
