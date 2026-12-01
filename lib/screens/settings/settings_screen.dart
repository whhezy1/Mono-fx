import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/settings.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';
import '../../widgets/security/biometric_dialogs.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    final s = app.settings;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('SETTINGS', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 2, fontSize: 10)),
        const SizedBox(height: 12),
        _card(context, 'DISPLAY', [
          _toggle(context, 'Hide amounts', s.hideAmounts, (v) => ctrl.updateSettings(s.copyWith(hideAmounts: v))),
          _toggle(context, 'Reduce motion', s.reduceMotion, (v) => ctrl.updateSettings(s.copyWith(reduceMotion: v))),
          _toggle(context, 'Keypad feedback', s.feedback, (v) => ctrl.updateSettings(s.copyWith(feedback: v))),
          _toggle(context, 'Speak results', s.speakResults, (v) => ctrl.updateSettings(s.copyWith(speakResults: v))),
          _pick<FontScale>(context, 'Font scale', s.fontScale, FontScale.values, (v) => v.name.toUpperCase(), (v) => ctrl.updateSettings(s.copyWith(fontScale: v))),
        ]),
        _card(context, 'SECURITY', [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Passcode lock', style: TextStyle(color: t.fg, fontSize: 14)),
            subtitle: Text(s.passcodeOn ? 'Enabled' : 'Disabled', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
            trailing: TextButton(
              onPressed: () => s.passcodeOn ? ctrl.disablePasscode() : _setPin(context, ref),
              child: Text(s.passcodeOn ? 'DISABLE' : 'SET PIN', style: TextStyle(color: t.z400)),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Biometric unlock', style: TextStyle(color: t.fg, fontSize: 14)),
            subtitle: Text(s.biometricOn ? 'Enabled' : 'Disabled', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
            trailing: TextButton(
              onPressed: () => s.biometricOn ? ctrl.disableBiometric() : _enableBiometric(context, ref),
              child: Text(s.biometricOn ? 'DISABLE' : 'ENABLE', style: TextStyle(color: t.z400)),
            ),
          ),
          if (s.passcodeOn || s.biometricOn)
            ListTile(contentPadding: EdgeInsets.zero, title: Text('Lock now', style: TextStyle(color: t.fg, fontSize: 14)), onTap: ctrl.lock),
        ]),
        _card(context, 'REGIONAL & PRECISION', [
          _toggle(context, 'Dot number format (1.250,50)', s.numberFormat == NumberFormatStyle.dot, (v) => ctrl.updateSettings(s.copyWith(numberFormat: v ? NumberFormatStyle.dot : NumberFormatStyle.comma))),
          _pick<PrecisionPrefSetting>(context, 'Precision', s.precision, PrecisionPrefSetting.values, (v) => switch (v) { PrecisionPrefSetting.auto => 'AUTO', PrecisionPrefSetting.d2 => '2', PrecisionPrefSetting.d4 => '4', PrecisionPrefSetting.d6 => '6' }, (v) => ctrl.updateSettings(s.copyWith(precision: v))),
        ]),
        _card(context, 'RATES & DATA', [
          _toggle(context, 'Data saver', s.dataSaver, (v) => ctrl.updateSettings(s.copyWith(dataSaver: v))),
          _toggle(context, 'Manual rate override', s.manualRate, (v) => ctrl.updateSettings(s.copyWith(manualRate: v))),
          if (s.manualRate)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Manual rate for ${app.from}/${app.to}', style: TextStyle(color: t.fg, fontSize: 14)),
              subtitle: Text(s.manualRates['${app.from}/${app.to}'] ?? 'Not set', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
              trailing: TextButton(onPressed: () => _editManualRate(context, ref), child: Text('EDIT', style: TextStyle(color: t.z400))),
            ),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('Export history CSV', style: TextStyle(color: t.fg, fontSize: 14)), trailing: Icon(Icons.ios_share, color: t.z400, size: 18), onTap: ctrl.exportHistoryCsv),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('Export data JSON', style: TextStyle(color: t.fg, fontSize: 14)), trailing: Icon(Icons.ios_share, color: t.z400, size: 18), onTap: ctrl.exportDataJson),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('Import data JSON', style: TextStyle(color: t.fg, fontSize: 14)), trailing: Icon(Icons.file_download_outlined, color: t.z400, size: 18), onTap: () => _import(context, ref)),
        ]),
        _card(context, 'ACCOUNT', [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(app.user?.name ?? 'Guest', style: TextStyle(color: t.fg)),
            subtitle: Text(app.user?.email ?? '', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
            trailing: TextButton(onPressed: ctrl.signOut, child: Text('SIGN OUT', style: TextStyle(color: t.z400))),
          ),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('Reset local data', style: TextStyle(color: t.fg, fontSize: 14)), onTap: () => _confirm(context, 'Reset local data?', 'This clears local accounts and data on this device.', ctrl.resetLocalData)),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('Delete account', style: TextStyle(color: t.z300, fontSize: 14)), onTap: () => _confirm(context, 'Delete account?', 'This removes the current account from this device.', ctrl.deleteAccount)),
        ]),
      ],
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> children) {
    final t = context.mono;
    final mono = context.monoText;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(24), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
        const SizedBox(height: 8),
        ...children,
      ]),
    );
  }

  Widget _toggle(BuildContext context, String label, bool value, ValueChanged<bool> onChanged) {
    final t = context.mono;
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: TextStyle(color: t.fg, fontSize: 14)),
      value: value,
      onChanged: onChanged,
      activeTrackColor: t.fg,
      activeThumbColor: t.bg,
    );
  }

  Widget _pick<T>(BuildContext context, String label, T value, List<T> values, String Function(T) name, ValueChanged<T> onChanged) {
    final t = context.mono;
    final mono = context.monoText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(label, style: TextStyle(color: t.fg, fontSize: 14))),
        Wrap(spacing: 6, children: [for (final v in values) InkWell(
          onTap: () => onChanged(v),
          borderRadius: BorderRadius.circular(999),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: v == value ? t.fg : t.bg, borderRadius: BorderRadius.circular(999), border: Border.all(color: v == value ? t.fg : t.line)),
            child: Text(name(v), style: mono.labelSmall?.copyWith(color: v == value ? t.bg : t.z400, fontSize: 9, letterSpacing: 1))),
        )]),
      ]),
    );
  }

  Future<void> _editManualRate(BuildContext context, WidgetRef ref) async {
    final app = ref.read(appControllerProvider);
    final key = '${app.from}/${app.to}';
    final c = TextEditingController(text: app.settings.manualRates[key] ?? '');
    final val = await showDialog<String>(context: context, builder: (ctx) {
      final t = ctx.mono;
      return AlertDialog(
        backgroundColor: t.bg,
        title: Text('MANUAL RATE $key', style: TextStyle(color: t.fg, fontSize: 14)),
        content: TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: TextStyle(color: t.fg), decoration: const InputDecoration(hintText: 'e.g. 1650.25')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: TextStyle(color: t.z500))),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text('SAVE', style: TextStyle(color: t.fg))),
        ],
      );
    });
    if (val == null) return;
    final n = double.tryParse(val);
    final ctrl = ref.read(appControllerProvider.notifier);
    final settings = ref.read(appControllerProvider).settings;
    final map = {...settings.manualRates};
    if (n != null && n > 0) { map[key] = val; ctrl.toast('MANUAL RATE SET'); } else { map.remove(key); ctrl.toast('MANUAL RATE CLEARED'); }
    ctrl.updateSettings(settings.copyWith(manualRates: map));
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final t = context.mono;
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.bg,
      title: Text('IMPORT JSON', style: TextStyle(color: t.fg, fontSize: 14)),
      content: TextField(controller: c, maxLines: 8, style: TextStyle(color: t.fg, fontSize: 12), decoration: const InputDecoration(hintText: 'Paste exported JSON or pick a file')),
      actions: [
        TextButton(onPressed: () async {
          try {
            final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
            final bytes = res?.files.single.bytes;
            if (bytes != null) c.text = utf8.decode(bytes, allowMalformed: true);
          } catch (_) {}
        }, child: Text('FILE', style: TextStyle(color: t.z400))),
        TextButton(onPressed: () async { final d = await Clipboard.getData('text/plain'); if (d?.text != null) c.text = d!.text!; }, child: Text('PASTE', style: TextStyle(color: t.z400))),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: TextStyle(color: t.z500))),
        TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text('IMPORT', style: TextStyle(color: t.fg))),
      ],
    ));
    if (raw != null && raw.isNotEmpty) await ref.read(appControllerProvider.notifier).importDataJson(raw);
  }

  Future<void> _enableBiometric(BuildContext context, WidgetRef ref) async {
    final ctrl = ref.read(appControllerProvider.notifier);
    if (!await ctrl.biometricsAvailable()) {
      ctrl.toast('BIOMETRIC NOT AVAILABLE');
      return;
    }
    final types = await ctrl.availableBiometrics();
    if (!context.mounted) return;
    final accepted = await askBiometricOptIn(context, ctrl.biometricLabel(types));
    if (accepted != true || !context.mounted) return;

    final settings = ref.read(appControllerProvider).settings;
    if (!settings.passcodeOn || settings.passcodeHash == null) {
      final pin = await askForPin(context, title: 'SET 4-DIGIT PIN FALLBACK');
      if (pin == null || !context.mounted) return;
      ctrl.setPasscode(pin);
    }
    final verified = await ctrl.authenticateBiometric();
    if (!context.mounted) return;
    if (!verified) {
      ctrl.toast('BIOMETRIC NOT VERIFIED');
      return;
    }
    ctrl.enableBiometric();
  }

  Future<void> _setPin(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final t = context.mono;
    final pin = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.bg,
      title: Text('SET 4-DIGIT PIN', style: TextStyle(color: t.fg, fontSize: 14)),
      content: TextField(controller: c, keyboardType: TextInputType.number, maxLength: 4, obscureText: true, style: TextStyle(color: t.fg), decoration: const InputDecoration(hintText: '••••')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: TextStyle(color: t.z500))),
        TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text('SAVE', style: TextStyle(color: t.fg))),
      ],
    ));
    if (pin != null) ref.read(appControllerProvider.notifier).setPasscode(pin);
  }

  Future<void> _confirm(BuildContext context, String title, String body, VoidCallback onOk) async {
    final t = context.mono;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.bg,
      title: Text(title, style: TextStyle(color: t.fg, fontSize: 16)),
      content: Text(body, style: TextStyle(color: t.z400)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: TextStyle(color: t.z500))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('CONFIRM', style: TextStyle(color: t.fg))),
      ],
    ));
    if (ok == true) onOk();
  }
}