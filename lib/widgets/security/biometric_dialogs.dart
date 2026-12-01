import 'package:flutter/material.dart';

import '../../theme/mono_theme.dart';

Future<bool?> askBiometricOptIn(BuildContext context, String label) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final t = ctx.mono;
      final mono = ctx.monoText;
      return AlertDialog(
        backgroundColor: t.bg,
        title: Text('USE $label?', style: TextStyle(color: t.fg, fontSize: 16, letterSpacing: 1.2)),
        content: Text(
          'Unlock MONO FX with this device instead of typing your passcode.',
          style: mono.labelSmall?.copyWith(color: t.z400, fontSize: 11, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('NOT NOW', style: TextStyle(color: t.z500))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('ENABLE', style: TextStyle(color: t.fg))),
        ],
      );
    },
  );
}

Future<String?> askForPin(BuildContext context, {required String title}) async {
  final c = TextEditingController();
  final pin = await showDialog<String>(
    context: context,
    builder: (ctx) {
      final t = ctx.mono;
      return AlertDialog(
        backgroundColor: t.bg,
        title: Text(title, style: TextStyle(color: t.fg, fontSize: 14)),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          style: TextStyle(color: t.fg),
          decoration: const InputDecoration(hintText: '••••'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('CANCEL', style: TextStyle(color: t.z500))),
          TextButton(
            onPressed: () {
              final v = c.text.trim();
              if (v.length == 4 && int.tryParse(v) != null) Navigator.pop(ctx, v);
            },
            child: Text('SAVE', style: TextStyle(color: t.fg)),
          ),
        ],
      );
    },
  );
  c.dispose();
  return pin;
}
