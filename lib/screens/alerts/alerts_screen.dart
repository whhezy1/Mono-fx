import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/alert.dart';
import '../../core/money/money.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Text('ALERTS', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
          const Spacer(),
          TextButton(onPressed: () => _editOrAdd(context, ref), child: Text('ADD', style: TextStyle(color: t.z400, fontSize: 11))),
        ]),
        const SizedBox(height: 8),
        if (app.alerts.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Text('NO ALERTS', style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 10, letterSpacing: 1.8)))),
        for (final a in app.alerts)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.line)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${a.from}/${a.to} ${a.dir.name.toUpperCase()} ${formatRate(a.target)}', style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
                Builder(builder: (_) {
                  final live = crossRate(app.rates, a.from, a.to);
                  final status = a.done ? 'TRIGGERED' : 'ACTIVE';
                  final liveTxt = live == null ? '' : ' · LIVE ${formatRate(live)}';
                  return Text('$status$liveTxt', style: mono.labelSmall?.copyWith(color: a.done ? t.z400 : t.z600, fontSize: 10, letterSpacing: 1.2));
                }),
              ])),
              IconButton(onPressed: () => _editOrAdd(context, ref, existing: a), icon: Icon(Icons.edit_outlined, color: t.z400, size: 18), tooltip: 'Edit'),
              if (a.done)
                IconButton(onPressed: () => ctrl.rearmAlert(a.id), icon: Icon(Icons.refresh, color: t.z400, size: 18), tooltip: 'Rearm'),
              IconButton(onPressed: () => ctrl.removeAlert(a.id), icon: Icon(Icons.close, color: t.z500, size: 18)),
            ]),
          ),
      ],
    );
  }

  Future<void> _editOrAdd(BuildContext context, WidgetRef ref, {RateAlert? existing}) async {
    final app = ref.read(appControllerProvider);
    final from = TextEditingController(text: existing?.from ?? app.from);
    final to = TextEditingController(text: existing?.to ?? app.to);
    final target = TextEditingController(text: existing != null ? formatRate(existing.target) : '');
    AlertDirection dir = existing?.dir ?? AlertDirection.above;
    await showDialog<void>(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setS) {
        final t = ctx.mono;
        return AlertDialog(
          backgroundColor: t.bg,
          title: Text(existing == null ? 'NEW ALERT' : 'EDIT ALERT', style: TextStyle(color: t.fg, fontSize: 14)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: from, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'From')),
            const SizedBox(height: 8),
            TextField(controller: to, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'To')),
            const SizedBox(height: 8),
            TextField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Target rate')),
            const SizedBox(height: 8),
            DropdownButton<AlertDirection>(value: dir, dropdownColor: t.bg, isExpanded: true, items: AlertDirection.values.map((d) => DropdownMenuItem(value: d, child: Text(d.name.toUpperCase(), style: TextStyle(color: t.fg)))).toList(), onChanged: (v) => setS(() => dir = v ?? dir)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: TextStyle(color: t.z500))),
            TextButton(onPressed: () {
              final n = double.tryParse(target.text.trim().replaceAll(',', ''));
              if (n != null && n > 0) {
                final ctrl = ref.read(appControllerProvider.notifier);
                final f = from.text.trim().toUpperCase();
                final tt = to.text.trim().toUpperCase();
                if (existing == null) {
                  ctrl.addAlert(f, tt, n, dir);
                } else {
                  ctrl.updateAlert(existing.id, from: f, to: tt, target: n, dir: dir);
                }
              }
              Navigator.pop(ctx);
            }, child: Text('SAVE', style: TextStyle(color: t.fg))),
          ],
        );
      });
    });
  }
}
