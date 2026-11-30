import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/currency_data.dart';
import '../../core/money/money.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';
import '../../widgets/chart/trend_chart.dart';
import '../../core/speech/speech_service.dart';
import '../../widgets/keypad/keypad.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    final rate = app.rate;
    final result = app.result;
    final fee = app.feePct;
    final net = result * (1 - fee / 100);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              _syncBanner(context, app),
              const SizedBox(height: 12),
              _quickChips(context, ref),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(28), border: Border.all(color: t.line)),
                child: Column(children: [
                  _currencyRow(context, label: 'FROM', code: app.from, amount: app.displayAmount(formatInput(app.raw)), onTap: () => _pickCurrency(context, ref, true), onAmountTap: ctrl.revealAmountsTemporarily),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(children: [
                      Expanded(child: Divider(color: t.line)),
                      IconButton(
                        onPressed: () { HapticFeedback.lightImpact(); ctrl.swapCurrencies(); },
                        icon: Icon(Icons.swap_vert_rounded, color: t.fg),
                        style: IconButton.styleFrom(side: BorderSide(color: t.line), backgroundColor: t.bg),
                      ),
                      Expanded(child: Divider(color: t.line)),
                    ]),
                  ),
                  _currencyRow(context, label: 'TO', code: app.to, amount: app.displayAmount(formatValue(result, app.to)), onTap: () => _pickCurrency(context, ref, false), onAmountTap: ctrl.revealAmountsTemporarily),
                  const SizedBox(height: 16),
                  Divider(color: t.line),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('RATE', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
                    Row(children: [
                      if (app.settings.manualRate)
                        Padding(padding: const EdgeInsets.only(right: 6), child: Text('MANUAL', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 9, letterSpacing: 1.2))),
                      Text(rate == null ? '—' : '1 ${app.from} = ${formatRate(rate)} ${app.to}', style: mono.bodySmall?.copyWith(color: t.z300, fontSize: 12)),
                      const SizedBox(width: 6),
                      InkWell(onTap: () { ctrl.addPair(app.from, app.to); ctrl.toast('PAIR SAVED'); }, child: Icon(Icons.star_border_rounded, size: 16, color: t.z500)),
                    ]),
                  ]),
                  if (fee > 0) ...[
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('FEE ${fee.toStringAsFixed(fee % 1 == 0 ? 0 : 1)}%', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
                      Text('-${app.displayAmount(formatValue(result * fee / 100, app.to))} ${app.to}', style: mono.bodySmall?.copyWith(color: t.z400, fontSize: 12)),
                    ]),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('YOU GET', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
                      Text('${app.displayAmount(formatValue(net, app.to))} ${app.to}', style: mono.bodySmall?.copyWith(color: t.fg, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
              _feeRow(context, ref),
              const SizedBox(height: 12),
              TrendChart(points: app.chartPoints, toCode: app.to, loading: app.chartLoading, estimated: app.chartEstimated),
              const SizedBox(height: 12),
              _watchlist(context, ref),
              const SizedBox(height: 8),
              Row(children: [
                TextButton.icon(
                  onPressed: () async {
                    await SpeechInputService.instance.listen(onResult: (text) {
                      final cleaned = text.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.');
                      if (cleaned.isNotEmpty) ctrl.setRaw(cleaned);
                    });
                    ctrl.toast('LISTENING…');
                  },
                  icon: Icon(Icons.mic_none, size: 16, color: t.z500),
                  label: Text('VOICE', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.2)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => ctrl.setPadOpen(!app.padOpen),
                  icon: Icon(app.padOpen ? Icons.keyboard_hide_outlined : Icons.keyboard_outlined, size: 16, color: t.z500),
                  label: Text(app.padOpen ? 'HIDE KEYPAD' : 'SHOW KEYPAD', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.2)),
                ),
              ]),
            ],
          ),
        ),
        if (app.padOpen) MonoKeypad(onKey: (k) { HapticFeedback.lightImpact(); ctrl.pressKey(k); }),
      ],
    );
  }

  Widget _syncBanner(BuildContext context, AppState app) {
    final t = context.mono;
    final mono = context.monoText;
    final text = switch (app.rateStatus) {
      RateStatus.live => 'LIVE RATES · SYNCED ${app.lastUpdated == null ? '' : fmtClock(app.lastUpdated!)}',
      RateStatus.cached => 'CACHED RATES · ${app.lastUpdated == null ? '' : fmtClock(app.lastUpdated!)}',
      RateStatus.offline => 'OFFLINE · USING CACHED/REFERENCE RATES',
      RateStatus.fallback => 'REFERENCE RATES · NOT LIVE DATA',
      RateStatus.boot => 'CONTACTING RATE SERVER…',
    };
    final dotColor = app.rateStatus == RateStatus.live ? t.fg : t.z600;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(999), border: Border.all(color: t.line)),
      child: Row(children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 9, letterSpacing: 1.5))),
        Text(app.online ? 'ONLINE' : 'OFFLINE', style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 9, letterSpacing: 1.5)),
      ]),
    );
  }

  Widget _quickChips(BuildContext context, WidgetRef ref) {
    final t = context.mono;
    final app = ref.watch(appControllerProvider);
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final code in quickCodes)
        InkWell(
          onTap: () { HapticFeedback.selectionClick(); ref.read(appControllerProvider.notifier).setTo(code); },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: app.to == code ? t.fg : t.bg, borderRadius: BorderRadius.circular(999), border: Border.all(color: app.to == code ? t.fg : t.line)),
            child: Text(code, style: TextStyle(color: app.to == code ? t.bg : t.z400, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
          ),
        ),
    ]);
  }

  Widget _currencyRow(BuildContext context, {required String label, required String code, required String amount, required VoidCallback onTap, VoidCallback? onAmountTap}) {
    final t = context.mono;
    final mono = context.monoText;
    final m = meta(code);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
      const SizedBox(height: 8),
      Row(children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(999), border: Border.all(color: t.line)),
            child: Row(children: [
              CircleAvatar(radius: 14, backgroundColor: t.fg, child: Text(m.symbol, style: TextStyle(color: t.bg, fontSize: 10, fontWeight: FontWeight.w700))),
              const SizedBox(width: 8),
              Text(code, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(width: 4),
              Icon(Icons.expand_more, color: t.z500, size: 16),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: onAmountTap,
            behavior: HitTestBehavior.opaque,
            child: Text(amount, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: t.fg, fontSize: 30, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    ]);
  }

  Widget _feeRow(BuildContext context, WidgetRef ref) {
    final t = context.mono;
    final mono = context.monoText;
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    const fees = [0.0, 1.5, 3.0, 5.0];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('BANK/CARD FEE SIMULATOR', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in fees)
            _feeChip(context, f == 0 ? '0% MID' : '${f.toStringAsFixed(f % 1 == 0 ? 0 : 1)}%', app.feePct == f, () => ctrl.setFeePct(f)),
        ]),
      ]),
    );
  }

  Widget _feeChip(BuildContext context, String label, bool selected, VoidCallback onTap) {
    final t = context.mono;
    return InkWell(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: selected ? t.fg : t.bg, border: Border.all(color: selected ? t.fg : t.line), borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: TextStyle(color: selected ? t.bg : t.z400, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1)),
      ),
    );
  }

  Widget _watchlist(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    if (app.pairs.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('WATCHLIST', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
        const SizedBox(height: 10),
        for (final p in app.pairs.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () { ctrl.setFrom(p.from); ctrl.setTo(p.to); },
              borderRadius: BorderRadius.circular(12),
              child: Row(children: [
                Expanded(child: Text('${p.from} → ${p.to}', style: TextStyle(color: t.fg, fontSize: 13, fontWeight: FontWeight.w600))),
                Text(() { final r = crossRate(app.rates, p.from, p.to); return r == null ? '—' : formatRate(r); }(), style: mono.bodySmall?.copyWith(color: t.z400, fontSize: 12)),
                IconButton(onPressed: () => ctrl.removePair(p.id), icon: Icon(Icons.close, size: 16, color: t.z600), visualDensity: VisualDensity.compact),
              ]),
            ),
          ),
      ]),
    );
  }

  Future<void> _pickCurrency(BuildContext context, WidgetRef ref, bool isFrom) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CurrencyPicker(initial: isFrom ? ref.read(appControllerProvider).from : ref.read(appControllerProvider).to),
    );
    if (selected != null) {
      final ctrl = ref.read(appControllerProvider.notifier);
      if (isFrom) {
        ctrl.setFrom(selected);
      } else {
        ctrl.setTo(selected);
      }
    }
  }
}

class _CurrencyPicker extends ConsumerStatefulWidget {
  const _CurrencyPicker({required this.initial});
  final String initial;
  @override
  ConsumerState<_CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends ConsumerState<_CurrencyPicker> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    final mono = context.monoText;
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final s = q.toLowerCase();
    final list = currencies.where((c) {
      return s.isEmpty || c.code.toLowerCase().contains(s) || c.name.toLowerCase().contains(s) || c.country.toLowerCase().contains(s);
    }).toList();
    final favs = list.where((c) => app.favs.contains(c.code)).toList();
    final rest = list.where((c) => !app.favs.contains(c.code)).toList();
    final ordered = [...favs, ...rest];
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scroll) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: t.z700, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => q = v),
            style: TextStyle(color: t.fg),
            decoration: const InputDecoration(hintText: 'Search currency or country'),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              itemCount: ordered.length,
              itemBuilder: (context, i) {
                final c = ordered[i];
                final selected = c.code == widget.initial;
                final fav = app.favs.contains(c.code);
                return ListTile(
                  onTap: () => Navigator.pop(context, c.code),
                  leading: CircleAvatar(backgroundColor: selected ? t.fg : t.panel, child: Text(c.symbol, style: TextStyle(color: selected ? t.bg : t.fg, fontSize: 11, fontWeight: FontWeight.w700))),
                  title: Text(c.code, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
                  subtitle: Text('${c.name} · ${c.country}', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(onPressed: () => ctrl.toggleFav(c.code), icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? t.fg : t.z600, size: 18)),
                    if (selected) Icon(Icons.check, color: t.fg),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
