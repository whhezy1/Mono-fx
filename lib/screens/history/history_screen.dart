import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ledger/ledger.dart';
import '../../core/money/money.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';
import '../../widgets/receipt/receipt_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    final q = _q.toLowerCase().trim();
    final items = app.history.where((e) {
      if (q.isEmpty) return true;
      final ref = entryRef(e).toLowerCase();
      return e.from.toLowerCase().contains(q) ||
          e.to.toLowerCase().contains(q) ||
          e.raw.contains(q) ||
          ref.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(children: [
            Row(children: [
              Text('HISTORY', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
              const Spacer(),
              if (app.history.isNotEmpty)
                TextButton(onPressed: ctrl.exportHistoryCsv, child: Text('CSV', style: TextStyle(color: t.z400, fontSize: 11))),
              if (app.history.isNotEmpty)
                TextButton(onPressed: ctrl.clearHistory, child: Text('CLEAR', style: TextStyle(color: t.z400, fontSize: 11))),
            ]),
            const SizedBox(height: 8),
            TextField(
              onChanged: (v) => setState(() => _q = v),
              style: TextStyle(color: t.fg, fontSize: 14),
              decoration: const InputDecoration(hintText: 'Search by currency, amount, or ref', isDense: true),
            ),
          ]),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(q.isEmpty ? 'NO CONVERSIONS YET' : 'NO MATCHES', style: mono.labelSmall?.copyWith(color: t.z600, letterSpacing: 1.8, fontSize: 10)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final e = items[i];
                    final fromAmt = app.displayAmount(formatValue(amountOf(e.raw), e.from));
                    final toAmt = app.displayAmount(formatValue(e.result, e.to));
                    return InkWell(
                      onTap: () => ctrl.restoreHistoryEntry(e),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.line)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text('$fromAmt ${e.from} → $toAmt ${e.to}', style: TextStyle(color: t.fg, fontWeight: FontWeight.w600, fontSize: 13))),
                            IconButton(onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: t.bg, builder: (_) => ReceiptSheet(entry: e)), icon: Icon(Icons.receipt_long_outlined, color: t.z400, size: 18), tooltip: 'Receipt'),
                            IconButton(onPressed: () => _assignFolder(context, ref, e.id), icon: Icon(Icons.folder_outlined, color: t.z400, size: 18), tooltip: 'Folder'),
                            IconButton(onPressed: () => ctrl.copyReceipt(e), icon: Icon(Icons.copy_outlined, color: t.z400, size: 18), tooltip: 'Copy'),
                            IconButton(onPressed: () => ctrl.deleteHistoryEntry(e.id), icon: Icon(Icons.close, color: t.z500, size: 18), tooltip: 'Delete'),
                          ]),
                          Text('1 ${e.from} = ${formatRate(e.rate)} ${e.to} · ${entryRef(e)}', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
                          if (e.feePct != null && e.feePct! > 0)
                            Text('FEE ${e.feePct}% SIMULATED', style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 9, letterSpacing: 1.2)),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _assignFolder(BuildContext context, WidgetRef ref, String entryId) async {
    final app = ref.read(appControllerProvider);
    final t = context.mono;
    if (app.folders.isEmpty) { ref.read(appControllerProvider.notifier).toast('NO FOLDERS — CREATE ONE IN FOLDERS'); return; }
    await showModalBottomSheet<void>(context: context, backgroundColor: t.bg, builder: (ctx) {
      final folders = ref.watch(appControllerProvider).folders;
      return SafeArea(child: ListView(padding: const EdgeInsets.all(16), shrinkWrap: true, children: [
        Text('ASSIGN TO FOLDER', style: context.monoText.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
        const SizedBox(height: 8),
        for (final f in folders)
          ListTile(title: Text(f.name, style: TextStyle(color: t.fg)), subtitle: Text(f.currency, style: TextStyle(color: t.z500, fontSize: 12)), onTap: () { ref.read(appControllerProvider.notifier).assignEntryToFolder(f.id, entryId); Navigator.pop(ctx); }),
      ]));
    });
  }
}