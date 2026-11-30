import 'package:flutter_test/flutter_test.dart';
import 'package:mono_fx/core/ledger/ledger.dart';
import 'package:mono_fx/core/models/conversion_entry.dart';

void main() {
  test('entryRef is stable and formatted', () {
    const e = ConversionEntry(id: 'e_abc123', ts: 0, raw: '10', from: 'USD', to: 'EUR', rate: 0.9, result: 9);
    expect(entryRef(e).startsWith('MF-'), isTrue);
    expect(entryRef(e).length, 9);
  });

  test('buildCsv has header and row', () {
    const e = ConversionEntry(id: 'e_1', ts: 1700000000000, raw: '100', from: 'USD', to: 'EUR', rate: 0.9, result: 90, feePct: 2);
    final csv = buildCsv([e]);
    expect(csv.split('\n').first, 'timestamp_iso,ref,from,to,amount,rate,result,fee_pct');
    expect(csv, contains('USD'));
    expect(csv, contains(',2'));
  });
}
