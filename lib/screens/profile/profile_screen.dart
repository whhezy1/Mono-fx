import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final t = context.mono;
    final mono = context.monoText;
    final user = app.user;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(28), border: Border.all(color: t.line)),
          child: Row(children: [
            CircleAvatar(radius: 28, backgroundColor: t.fg, child: Text(initialsOf(user?.name ?? 'Guest'), style: TextStyle(color: t.bg, fontWeight: FontWeight.w700))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user?.name ?? 'Guest', style: TextStyle(color: t.fg, fontSize: 20, fontWeight: FontWeight.w700)),
              Text(user?.email ?? '', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10)),
            ])),
            if (user != null && user.id != guestId)
              IconButton(onPressed: () => _edit(context, ref), icon: Icon(Icons.edit_outlined, color: t.z400)),
          ]),
        ),
        const SizedBox(height: 16),
        _stat(context, 'CONVERSIONS', '${app.history.length}'),
        _stat(context, 'FOLDERS', '${app.folders.length}'),
        _stat(context, 'ALERTS', '${app.alerts.length}'),
        _stat(context, 'FAVORITES', '${app.favs.length}'),
        _stat(context, 'WATCHLIST', '${app.pairs.length}'),
        _stat(context, 'THEME', app.theme.name.toUpperCase()),
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final user = ref.read(appControllerProvider).user;
    if (user == null) return;
    final name = TextEditingController(text: user.name);
    final email = TextEditingController(text: user.email);
    final t = context.mono;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.bg,
      title: Text('EDIT ACCOUNT', style: TextStyle(color: t.fg, fontSize: 14)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 8),
        TextField(controller: email, style: TextStyle(color: t.fg), decoration: const InputDecoration(labelText: 'Email')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: TextStyle(color: t.z500))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('SAVE', style: TextStyle(color: t.fg))),
      ],
    ));
    if (ok == true) {
      final err = ref.read(appControllerProvider.notifier).updateAccount(name: name.text, email: email.text);
      if (err != null) ref.read(appControllerProvider.notifier).toast(err);
    }
  }

  Widget _stat(BuildContext context, String label, String value) {
    final t = context.mono;
    final mono = context.monoText;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.line)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
        Text(value, style: TextStyle(color: t.fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}