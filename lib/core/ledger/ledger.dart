import '../constants/currency_data.dart';
import '../constants/flags.dart';
import '../models/auth_user.dart';
import '../models/conversion_entry.dart';
import '../money/money.dart';

String entryRef(ConversionEntry e) {
  final parsed = int.tryParse(e.id, radix: 36) ?? e.id.hashCode & 0x7fffffff;
  final base = parsed.toRadixString(36).toUpperCase().padLeft(6, 'X');
  return 'MF-${base.substring(base.length - 6)}';
}

String stamp(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts).toUtc();
  final date = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final time = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
  return '$date $time';
}

String receiptText(ConversionEntry e, AuthUser? user) {
  final fm = meta(e.from);
  final tm = meta(e.to);
  final line = '─' * 34;
  final lines = <String>[
    '◐ MONO FX — CONVERSION RECEIPT',
    line,
    'REF       ${entryRef(e)}',
    'DATE      ${stamp(e.ts)} UTC',
    user == null ? 'ACCOUNT   GUEST' : 'ACCOUNT   ${user.name} <${user.email}>',
    line,
    'SEND      ${flagOf(e.from)} ${e.from} · ${fm.country}',
    '          ${formatValue(amountOf(e.raw), e.from)} ${e.from}',
    'RATE      1 ${e.from} = ${formatRate(e.rate)} ${e.to}',
  ];
  if (e.feePct != null && e.feePct! > 0) {
    lines.addAll([
      'FEE       ${e.feePct}% SIMULATED MARKUP',
      '          −${formatValue(e.result * (e.feePct! / 100), e.to)} ${e.to}',
      'NET GET   ${formatValue(e.result * (1 - e.feePct! / 100), e.to)} ${e.to}',
    ]);
  }
  lines.addAll([
    'RECEIVE   ${flagOf(e.to)} ${e.to} · ${tm.country}',
    '          ${formatValue(e.result, e.to)} ${e.to}',
    line,
    'LINK      ${deepLinkForEntry(e)}',
    'RATES BY OPEN-ER-API · INDICATIVE ONLY',
    'MONOFX — STRICTLY BLACK & WHITE',
  ]);
  return lines.join('\n');
}

String buildCsv(List<ConversionEntry> entries) {
  const head = 'timestamp_iso,ref,from,to,amount,rate,result,fee_pct';
  final rows = entries.map((e) {
    final iso = DateTime.fromMillisecondsSinceEpoch(e.ts).toUtc().toIso8601String();
    final amount = amountOf(e.raw);
    final result = double.parse(e.result.toStringAsFixed(8));
    final fee = e.feePct ?? 0;
    return [iso, entryRef(e), e.from, e.to, amount, e.rate, result, fee].join(',');
  });
  return [head, ...rows].join('\n');
}

const appUrl = 'https://monofx.app';

String deepLinkForEntry(ConversionEntry e) {
  final amount = amountOf(e.raw);
  return 'monofx://convert?from=${Uri.encodeComponent(e.from)}&to=${Uri.encodeComponent(e.to)}&amount=${Uri.encodeComponent(amount.toString())}';
}

Uri whatsappUrl(String text) => Uri.parse('https://api.whatsapp.com/send?text=${Uri.encodeComponent(text)}');
Uri telegramUrl(String text) => Uri.parse('https://t.me/share/url?url=${Uri.encodeComponent(appUrl)}&text=${Uri.encodeComponent(text)}');
Uri xUrl(String text) => Uri.parse('https://x.com/intent/post?text=${Uri.encodeComponent(text)}');
Uri facebookUrl(String text) => Uri.parse('https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(appUrl)}&quote=${Uri.encodeComponent(text)}');
Uri redditUrl(String text) {
  final title = text.split('\n').first;
  final short = title.length > 120 ? title.substring(0, 120) : title;
  return Uri.parse('https://www.reddit.com/submit?url=${Uri.encodeComponent(appUrl)}&title=${Uri.encodeComponent(short)}');
}
Uri emailUrl(ConversionEntry e, String text) => Uri.parse('mailto:?subject=${Uri.encodeComponent('MONO FX Receipt ${entryRef(e)}')}&body=${Uri.encodeComponent(text)}');
Uri smsUrl(String text) => Uri.parse('sms:?body=${Uri.encodeComponent(text)}');

const pasteAppUrls = <String, String>{
  'linkedin': 'https://www.linkedin.com/feed/',
  'snapchat': 'https://www.snapchat.com/',
  'instagram': 'https://www.instagram.com/',
};
