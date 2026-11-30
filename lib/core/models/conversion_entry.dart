import '../money/money.dart';

class ConversionEntry {
  const ConversionEntry({
    required this.id,
    required this.ts,
    required this.raw,
    required this.from,
    required this.to,
    required this.rate,
    required this.result,
    this.feePct,
  });

  final String id;
  final int ts;
  final String raw;
  final String from;
  final String to;
  final double rate;
  final double result;
  final double? feePct;

  double get amount => amountOf(raw);

  Map<String, dynamic> toJson() => {
        'id': id,
        'ts': ts,
        'raw': raw,
        'from': from,
        'to': to,
        'rate': rate,
        'result': result,
        if (feePct != null) 'feePct': feePct,
      };

  static ConversionEntry? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final ts = m['ts'];
    final rawAmount = m['raw'];
    final from = m['from'];
    final to = m['to'];
    final rate = m['rate'];
    final result = m['result'];
    final feePct = m['feePct'];
    if (id is! String || ts is! num || rawAmount is! String || !isValidRaw(rawAmount)) return null;
    if (from is! String || to is! String) return null;
    if (rate is! num || !rate.toDouble().isFinite) return null;
    if (result is! num || !result.toDouble().isFinite) return null;
    if (feePct != null && (feePct is! num || !feePct.toDouble().isFinite)) return null;
    return ConversionEntry(
      id: id,
      ts: ts.toInt(),
      raw: rawAmount,
      from: from,
      to: to,
      rate: rate.toDouble(),
      result: result.toDouble(),
      feePct: feePct == null ? null : (feePct as num).toDouble(),
    );
  }
}
