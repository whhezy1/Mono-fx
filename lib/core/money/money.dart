import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../constants/currency_data.dart';

enum PrecisionPref { auto, d2, d4, d6 }

class FormatConfig {
  const FormatConfig({this.locale = 'en_US', this.precision = PrecisionPref.auto});

  final String locale;
  final PrecisionPref precision;

  FormatConfig copyWith({String? locale, PrecisionPref? precision}) {
    return FormatConfig(
      locale: locale ?? this.locale,
      precision: precision ?? this.precision,
    );
  }
}

FormatConfig _format = const FormatConfig();

void configureFormatting({String? locale, PrecisionPref? precision}) {
  _format = _format.copyWith(locale: locale, precision: precision);
}

FormatConfig get formatConfig => _format;

double? crossRate(Map<String, double>? rates, String from, String to) {
  if (rates == null) return null;
  final f = rates[from];
  final t = rates[to];
  if (f == null || t == null || !f.isFinite || !t.isFinite || f == 0) return null;
  final value = t / f;
  return double.parse(value.toStringAsFixed(10));
}

int decimalsFor(String code, double value) {
  final high = highDecimal[code];
  if (high != null) return high;
  if (_format.precision != PrecisionPref.auto) {
    return switch (_format.precision) {
      PrecisionPref.d2 => 2,
      PrecisionPref.d4 => 4,
      PrecisionPref.d6 => 6,
      PrecisionPref.auto => 2,
    };
  }
  if (zeroDecimal.contains(code)) return 0;
  final a = value.abs();
  if (a > 0 && a < 0.0001) return 6;
  if (a > 0 && a < 1) return 4;
  return 2;
}

String formatValue(double value, String code) {
  if (!value.isFinite) return '—';
  final d = decimalsFor(code, value);
  final fmt = NumberFormat.currency(locale: _format.locale, symbol: '', decimalDigits: d);
  return fmt.format(value).trim();
}

String formatRate(double value) {
  if (!value.isFinite) return '—';
  if (value > 0 && value < 0.0001) return value.toStringAsPrecision(3);
  final d = value >= 1000 ? 2 : value >= 0.01 ? 4 : 6;
  final minD = math.min(d, 4);
  final fmt = NumberFormat.decimalPattern(_format.locale)
    ..minimumFractionDigits = minD
    ..maximumFractionDigits = d;
  return fmt.format(value);
}

const exprOps = '+−×÷';
const _opMap = {'−': '-', '×': '*', '÷': '/'};

double? evalExpression(String raw) {
  if (raw.isEmpty) return null;
  var s = raw.split('').map((c) => _opMap[c] ?? c).join();
  if (s.startsWith('-')) s = '0$s';
  if (!RegExp(r'^[\d.+\-*/]+$').hasMatch(s)) return null;

  final nums = <double>[];
  final ops = <String>[];
  final re = RegExp(r'(\d*\.?\d+)|([+\-*/])');
  var lastEnd = 0;
  for (final m in re.allMatches(s)) {
    if (m.start != lastEnd) return null;
    lastEnd = m.end;
    final numStr = m.group(1);
    final opStr = m.group(2);
    if (numStr != null) {
      final n = double.tryParse(numStr);
      if (n == null) return null;
      nums.add(n);
    } else if (opStr != null) {
      ops.add(opStr);
    }
  }
  if (lastEnd != s.length || nums.isEmpty) return null;
  if (ops.length > nums.length - 1 && ops.length != nums.length) return null;

  final values = [...nums];
  final operators = ops.sublist(0, nums.length - 1);

  var i = 0;
  while (i < operators.length) {
    if (operators[i] == '*' || operators[i] == '/') {
      final right = values[i + 1];
      final r = operators[i] == '*' ? values[i] * right : (right == 0 ? double.infinity : values[i] / right);
      values
        ..removeAt(i + 1)
        ..removeAt(i)
        ..insert(i, r);
      operators.removeAt(i);
    } else {
      i++;
    }
  }

  var acc = values[0];
  for (var j = 0; j < operators.length; j++) {
    acc = operators[j] == '+' ? acc + values[j + 1] : acc - values[j + 1];
  }
  return acc.isFinite ? acc : null;
}

double amountOf(String raw) => evalExpression(raw) ?? 0;

String _groupSegment(String seg, String locale) {
  if (seg.isEmpty) return '';
  final parts = seg.split('.');
  final intPart = parts[0].isEmpty ? '0' : parts[0];
  try {
    final grouped = NumberFormat.decimalPattern(locale).format(int.parse(intPart));
    return seg.contains('.') ? '$grouped.${parts.length > 1 ? parts[1] : ''}' : grouped;
  } catch (_) {
    return seg;
  }
}

String formatInput(String raw) {
  if (raw.isEmpty) return '0';
  final re = RegExp(r'([+−×÷])');
  final parts = <String>[];
  var last = 0;
  for (final m in re.allMatches(raw)) {
    parts.add(raw.substring(last, m.start));
    parts.add(m.group(1)!);
    last = m.end;
  }
  parts.add(raw.substring(last));
  if (parts.length == 1) {
    final g = _groupSegment(raw, _format.locale);
    return g.isEmpty ? '0' : g;
  }
  return parts.map((p) {
    if (p.length == 1 && exprOps.contains(p)) return ' $p ';
    return _groupSegment(p, _format.locale);
  }).join();
}

bool isValidRaw(String? raw) {
  if (raw == null || raw.isEmpty || raw.length > 48) return false;
  return RegExp(r'^-?(\d{0,12}(\.\d{0,8})?)([+×÷−](?![+×÷−])(\d{0,12}(\.\d{0,8})?)?)*$').hasMatch(raw);
}

double parseAmount(String raw) {
  final n = double.tryParse(raw);
  return n != null && n.isFinite ? n : 0;
}

int hashString(String s) {
  var h = 0x811c9dc5;
  for (var i = 0; i < s.length; i++) {
    h ^= s.codeUnitAt(i);
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h >>> 0;
}

double Function() mulberry32(int seed) {
  var a = seed;
  return () {
    a = (a + 0x6d2b79f5) & 0xffffffff;
    var t = (a ^ (a >>> 15)) & 0xffffffff;
    t = (t * (1 | a)) & 0xffffffff;
    t = (t + ((t ^ (t >>> 7)) * (61 | t) & 0xffffffff)) & 0xffffffff;
    t ^= (t >>> 14);
    return (t >>> 0) / 4294967296;
  };
}

String isoDay(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String fmtDayShort(String iso) {
  final d = DateTime.parse('${iso}T00:00:00');
  return DateFormat('MMM d', 'en_US').format(d);
}

String fmtClock(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  return DateFormat('HH:mm:ss', 'en_GB').format(d);
}

class HistoryPoint {
  const HistoryPoint({required this.date, required this.value});
  final String date;
  final double value;
}

List<HistoryPoint> syntheticHistory(String from, String to, double endRate, {int days = 7}) {
  final rand = mulberry32(hashString('$from/$to/${isoDay(DateTime.now())}'));
  final values = <double>[endRate];
  for (var i = 1; i < days; i++) {
    final delta = (rand() - 0.5) * 0.012;
    final prev = values.first;
    final next = prev / (1 + delta);
    values.insert(0, double.parse(next.toStringAsFixed(10)));
  }
  final today = DateTime.now();
  return List<HistoryPoint>.generate(days, (i) {
    final d = today.subtract(Duration(days: days - 1 - i));
    return HistoryPoint(date: isoDay(d), value: values[i]);
  });
}
