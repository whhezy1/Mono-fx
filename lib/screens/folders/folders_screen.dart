import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/folder.dart';
import '../../core/money/money.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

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
          Text('FOLDERS', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
          const Spacer(),
          TextButton(onPressed: () => _editOrAdd(context, ref), child: Text('ADD', style: TextStyle(color: t.z400, fontSize: 11))),
        ]),
        const SizedBox(height: 8),
        if (app.folders.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Text('NO FOLDERS', style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 10, letterSpacing: 1.8)))),
        for (final f in app.folders)
          Builder(builder: (_) {
            final spent = ctrl.folderSpent(f);
            final hasBudget = f.budget > 0;
            final pct = hasBudget ? (spent / f.budget).clamp(0.0, 1.0) : 0.0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(f.name, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
                    Text('${f.entryIds.length} entries · ${formatValue(spent, f.currency)} ${f.currency}${hasBudget ? ' / ${formatValue(f.budget, f.currency)}' : ''}', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
                  ])),
                  IconButton(onPressed: () => _editOrAdd(context, ref, existing: f), icon: Icon(Icons.edit_outlined, color: t.z400, size: 18)),
                  IconButton(onPressed: () => ctrl.deleteFolder(f.id), icon: Icon(Icons.close, color: t.z500, size: 18)),
                ]),
                if (hasBudget) ...[
                  const SizedBox(height: 8),
                  ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: pct, minHeight: 4, backgroundColor: t.line, valueColor: AlwaysStoppedAnimation<Color>(pct >= 1 ? t.z300 : t.fg))),
                ],
              ]),
            );
          }),
      ],
    );
  }

  Future<void> _editOrAdd(BuildContext context, WidgetRef ref, {ExpenseFolder? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final currency = TextEditingController(text: existing?.currency ?? 'USD');
    final budget = TextEditingController(text: existing != null ? existing.budget.toStringAsFixed(0) : '0');
    final ok = await showDialog<bool>(context: context, builder: (ctx) {
      final t = ctx.mono;
      return AlertDialog(
        backgroundColor: t.bg,
        title: Text(existing == null ? 'NEW FOLDER' : 'EDIT FOLDER', style: TextStyle(color: t.fg, fontSize: 14)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 8),
          TextField(controller: currency, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Currency')),
          const SizedBox(height: 8),
          TextField(controller: budget, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Budget (0 = none)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: TextStyle(color: t.z500))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('SAVE', style: TextStyle(color: t.fg))),
        ],
      );
    });
    if (ok == true && name.text.trim().isNotEmpty) {
      final ctrl = ref.read(appControllerProvider.notifier);
      final c = currency.text.trim().toUpperCase();
      final b = double.tryParse(budget.text.trim()) ?? 0;
      if (existing == null) {
        ctrl.addFolder(name.text, c, b);
      } else {
        ctrl.updateFolder(existing.copyWith(name: name.text.trim(), currency: c, budget: b));
      }
    }
  }
}
