import 'package:flutter/material.dart';

import '../../theme/mono_theme.dart';

class MonoKeypad extends StatelessWidget {
  const MonoKeypad({super.key, required this.onKey});

  final void Function(String key) onKey;

  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    Widget btn(String key, {bool accent = false, int flex = 1}) {
      final bg = accent ? t.fg : t.panel;
      final fg = accent ? t.bg : t.fg;
      final border = accent ? t.fg : t.line;
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => onKey(key),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 52,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
                alignment: Alignment.center,
                child: Text(key, style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [btn('C'), btn('⌫'), btn('%'), btn('÷')]),
        Row(children: [btn('7'), btn('8'), btn('9'), btn('×')]),
        Row(children: [btn('4'), btn('5'), btn('6'), btn('−')]),
        Row(children: [btn('1'), btn('2'), btn('3'), btn('+')]),
        Row(children: [btn('.'), btn('0'), btn('=', accent: true, flex: 2)]),
      ]),
    );
  }
}
