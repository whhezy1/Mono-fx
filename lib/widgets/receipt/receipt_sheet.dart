import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ledger/ledger.dart';
import '../../core/models/conversion_entry.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class ReceiptSheet extends ConsumerWidget {
  const ReceiptSheet({super.key, required this.entry});
  final ConversionEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.mono;
    final mono = context.monoText;
    final ctrl = ref.read(appControllerProvider.notifier);
    final text = receiptText(entry, ref.watch(appControllerProvider).user);
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scroll) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: t.z700, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            Row(children: [
              Text('RECEIPT ${entryRef(entry)}', style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 10, letterSpacing: 1.8)),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close, color: t.z500)),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                controller: scroll,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
                  child: SelectableText(text, style: mono.bodySmall?.copyWith(color: t.z300, fontSize: 11, height: 1.6)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _btn(context, 'COPY', () async { await Clipboard.setData(ClipboardData(text: text)); ctrl.toast('RECEIPT COPIED'); })),
              const SizedBox(width: 10),
              Expanded(child: _btn(context, 'SHARE', () { ctrl.shareReceipt(entry); })),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, String label, VoidCallback onTap) {
    final t = context.mono;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(foregroundColor: t.fg, side: BorderSide(color: t.line), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      child: Text(label, style: const TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
    );
  }
}