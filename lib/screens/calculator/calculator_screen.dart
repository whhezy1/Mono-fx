import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../theme/mono_theme.dart';
import '../../widgets/keypad/keypad.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});
  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  String _raw = '0';
  bool _tipMode = false;
  double _tipPct = 10;
  int _split = 2;

  void _press(String k) {
    setState(() {
      var raw = _raw;
      if (k == 'C') { raw = ''; }
      else if (k == '⌫') { raw = raw.isNotEmpty ? raw.substring(0, raw.length - 1) : ''; }
      else if (k == '=') { final v = evalExpression(raw); if (v != null) raw = v.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), ''); }
      else if (k == '.') { final seg = raw.split(RegExp(r'[+−×÷]')).last; if (!seg.contains('.')) raw = raw.isEmpty ? '0.' : '$raw.'; }
      else if (exprOps.contains(k)) { if (raw.isEmpty) { return; } if (exprOps.contains(raw[raw.length - 1])) { raw = raw.substring(0, raw.length - 1) + k; } else { raw = '$raw$k'; } }
      else if (k == '%') { final m = RegExp(r'(.*[+−×÷])?(\d*\.?\d+)$').firstMatch(raw); if (m != null) { final p = m.group(1) ?? ''; final n = double.tryParse(m.group(2)!); if (n != null) { raw = '$p${(n / 100).toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '')}'; } } }
      else if (RegExp(r'^\d$').hasMatch(k)) { final seg = raw.split(RegExp(r'[+−×÷]')).last; final parts = seg.split('.'); if (parts[0].length >= 12 && !seg.contains('.')) { return; } if (parts.length > 1 && parts[1].length >= 8) { return; } raw = raw == '0' ? k : '$raw$k'; }
      _raw = raw;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    final mono = context.monoText;
    final amt = amountOf(_raw);
    final tip = amt * _tipPct / 100;
    final total = amt + tip;
    final per = _split > 0 ? total / _split : total;
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: Row(children: [
        Text('CALCULATOR', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
        const Spacer(),
        TextButton(onPressed: () => setState(() => _tipMode = !_tipMode), child: Text(_tipMode ? 'CLASSIC' : 'TIP SPLIT', style: TextStyle(color: t.z400, fontSize: 11))),
      ])),
      Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(24), border: Border.all(color: t.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(_raw.isEmpty ? '0' : formatInput(_raw), style: TextStyle(color: t.fg, fontSize: 36, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('= ${formatValue(evalExpression(_raw) ?? 0, 'USD')}', style: mono.bodySmall?.copyWith(color: t.z400, fontSize: 12)),
        ])),
        if (_tipMode) ...[
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('TIP ${_tipPct.toStringAsFixed(0)}%', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
            Slider(value: _tipPct, min: 0, max: 30, divisions: 30, activeColor: t.fg, inactiveColor: t.line, onChanged: (v) => setState(() => _tipPct = v)),
            Text('SPLIT $_split', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
            Slider(value: _split.toDouble(), min: 1, max: 12, divisions: 11, activeColor: t.fg, inactiveColor: t.line, onChanged: (v) => setState(() => _split = v.round())),
            const SizedBox(height: 8),
            _row(context, 'TIP', formatValue(tip, 'USD')),
            _row(context, 'TOTAL', formatValue(total, 'USD')),
            _row(context, 'PER PERSON', formatValue(per, 'USD')),
          ])),
        ],
      ])),
      MonoKeypad(onKey: _press),
    ]);
  }

  Widget _row(BuildContext context, String k, String v) {
    final t = context.mono;
    final mono = context.monoText;
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(k, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.5)), Text(v, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600))]));
  }
}