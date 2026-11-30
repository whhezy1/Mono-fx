import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth.dart';
import '../../state/app_controller.dart';
import '../../theme/mono_theme.dart';
import '../alerts/alerts_screen.dart';
import '../basket/basket_screen.dart';
import '../calculator/calculator_screen.dart';
import '../folders/folders_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final t = context.mono;
    final mono = context.monoText;
    final user = app.user;
    return Scaffold(
      drawer: Drawer(
        backgroundColor: t.bg,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('◐ MONO FX', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(user?.name.toUpperCase() ?? 'GUEST', style: mono.labelSmall?.copyWith(color: t.z500, letterSpacing: 1.8, fontSize: 10)),
                ]),
              ),
              Divider(color: t.line, height: 1),
              _nav(context, ref, AppView.home, 'CONVERTER', Icons.swap_vert_rounded),
              _nav(context, ref, AppView.basket, 'BASKET', Icons.grid_view_rounded),
              _nav(context, ref, AppView.history, 'HISTORY', Icons.receipt_long_rounded),
              _nav(context, ref, AppView.alerts, 'ALERTS', Icons.notifications_none_rounded),
              _nav(context, ref, AppView.folders, 'FOLDERS', Icons.folder_outlined),
              _nav(context, ref, AppView.calculator, 'CALCULATOR', Icons.calculate_outlined),
              _nav(context, ref, AppView.profile, 'PROFILE', Icons.person_outline_rounded),
              _nav(context, ref, AppView.settings, 'SETTINGS', Icons.tune_rounded),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: () { Navigator.pop(context); ctrl.signOut(); },
                  style: OutlinedButton.styleFrom(foregroundColor: t.fg, side: BorderSide(color: t.line), minimumSize: const Size.fromHeight(46)),
                  child: const Text('SIGN OUT'),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        title: Column(children: [
          Text('◐ MONO FX', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: t.fg, letterSpacing: 1.5)),
          Text('${(user?.name ?? 'Guest').split(' ').first.toUpperCase()}\'S CONSOLE', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 9, letterSpacing: 1.8)),
        ]),
        centerTitle: true,
        actions: [
          IconButton(onPressed: ctrl.toggleTheme, icon: Icon(app.theme == AppThemeMode.dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined, color: t.z400)),
          IconButton(onPressed: () => ctrl.refreshRates(force: true), icon: Icon(app.refreshing ? Icons.sync : Icons.refresh, color: t.z400)),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => ctrl.setView(AppView.settings),
              borderRadius: BorderRadius.circular(20),
              child: CircleAvatar(radius: 16, backgroundColor: t.fg, child: Text(initialsOf(user?.name ?? 'Guest'), style: TextStyle(color: t.bg, fontSize: 10, fontWeight: FontWeight.w700))),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (app.toast != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: t.fg,
                child: Text(app.toast!, textAlign: TextAlign.center, style: mono.labelSmall?.copyWith(color: t.bg, fontSize: 10, letterSpacing: 1.5)),
              ),
            Expanded(child: _view(app.view)),
          ],
        ),
      ),
    );
  }

  Widget _nav(BuildContext context, WidgetRef ref, AppView view, String label, IconData icon) {
    final app = ref.watch(appControllerProvider);
    final t = context.mono;
    final selected = app.view == view;
    return ListTile(
      leading: Icon(icon, color: selected ? t.fg : t.z500),
      title: Text(label, style: TextStyle(color: selected ? t.fg : t.z400, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2)),
      selected: selected,
      selectedTileColor: t.panel,
      onTap: () { Navigator.pop(context); ref.read(appControllerProvider.notifier).setView(view); },
    );
  }

  Widget _view(AppView view) {
    return switch (view) {
      AppView.home => const HomeScreen(),
      AppView.basket => const BasketScreen(),
      AppView.history => const HistoryScreen(),
      AppView.alerts => const AlertsScreen(),
      AppView.folders => const FoldersScreen(),
      AppView.calculator => const CalculatorScreen(),
      AppView.profile => const ProfileScreen(),
      AppView.settings => const SettingsScreen(),
    };
  }
}
