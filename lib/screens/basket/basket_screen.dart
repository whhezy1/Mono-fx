import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/currency_data.dart';
import '../../core/money/money.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class BasketScreen extends ConsumerWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    final amount = app.amount;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Text('BASKET', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
          const Spacer(),
          TextButton(onPressed: () => _editTargets(context, ref), child: Text('EDIT', style: TextStyle(color: t.z400, fontSize: 11))),
          IconButton(
            onPressed: () async {
              final lines = <String>['${formatValue(amount, app.from)} ${app.from}'];
              for (final code in app.basketTargets) {
                final r = crossRate(app.rates, app.from, code);
                if (r != null) lines.add('${formatValue(amount * r, code)} $code');
              }
              await Clipboard.setData(ClipboardData(text: lines.join('\n')));
              ctrl.toast('BASKET COPIED');
            },
            icon: Icon(Icons.copy_outlined, color: t.z400, size: 18),
            tooltip: 'Copy basket',
          ),
        ]),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: ctrl.revealAmountsTemporarily,
          child: Text(app.displayAmount('${formatValue(amount, app.from)} ${app.from}'), style: TextStyle(color: t.fg, fontSize: 28, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 16),
        for (final code in app.basketTargets)
          Builder(builder: (context) {
            final r = crossRate(app.rates, app.from, code);
            final val = r == null ? null : amount * r;
            final m = meta(code);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.line)),
              child: Row(children: [
                CircleAvatar(radius: 16, backgroundColor: t.bg, child: Text(m.symbol, style: TextStyle(color: t.fg, fontSize: 10, fontWeight: FontWeight.w700))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(code, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
                  Text(m.name, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
                ])),
                GestureDetector(
                  onTap: ctrl.revealAmountsTemporarily,
                  child: Text(val == null ? '—' : app.displayAmount(formatValue(val, code)), style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
                ),
              ]),
            );
          }),
      ],
    );
  }

  Future<void> _editTargets(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.mono.bg,
      builder: (_) => const _BasketTargetsSheet(),
    );
  }
}

class _BasketTargetsSheet extends ConsumerStatefulWidget {
  const _BasketTargetsSheet();
  @override
  ConsumerState<_BasketTargetsSheet> createState() => _BasketTargetsSheetState();
}

class _BasketTargetsSheetState extends ConsumerState<_BasketTargetsSheet> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    final mono = context.monoText;
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final list = currencies.where((c) {
      final s = q.toLowerCase();
      return s.isEmpty || c.code.toLowerCase().contains(s) || c.name.toLowerCase().contains(s);
    }).toList();
    return DraggableScrollableSheet(
      initialChildSize: 0.85, minChildSize: 0.5, maxChildSize: 0.95, expand: false,
      builder: (context, scroll) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: t.z700, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Text('BASKET TARGETS (MAX 10)', style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 10, letterSpacing: 1.8)),
          const SizedBox(height: 12),
          TextField(onChanged: (v) => setState(() => q = v), style: TextStyle(color: t.fg), decoration: const InputDecoration(hintText: 'Search currencies')),
          const SizedBox(height: 8),
          Expanded(child: ListView.builder(controller: scroll, itemCount: list.length, itemBuilder: (context, i) {
            final c = list[i];
            final selected = app.basketTargets.contains(c.code);
            return CheckboxListTile(
              value: selected,
              onChanged: (_) => ctrl.toggleBasketTarget(c.code),
              activeColor: t.fg,
              checkColor: t.bg,
              side: BorderSide(color: t.line),
              title: Text(c.code, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
              subtitle: Text(c.name, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
              controlAffinity: ListTileControlAffinity.trailing,
            );
          })),
        ]),
      ),
    );
  }
}