import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state/app_controller.dart';
import 'theme/mono_theme.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/auth/pin_lock_screen.dart';
import 'screens/shell/app_shell.dart';

class MonoFxApp extends ConsumerWidget {
  const MonoFxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appControllerProvider);
    final themeMode = app.theme == AppThemeMode.light ? ThemeMode.light : ThemeMode.dark;
    return MaterialApp(
      title: 'MONO FX',
      debugShowCheckedModeBanner: false,
      theme: MonoTheme.light(),
      darkTheme: MonoTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(app.settings.fontZoom),
            disableAnimations: app.settings.reduceMotion,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: app.booting
          ? const BootScreen()
          : (app.user == null ? const AuthScreen() : (app.locked ? const PinLockScreen() : const AppShell())),
    );
  }
}

class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    return Scaffold(
      backgroundColor: t.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'MONO FX',
              style: TextStyle(color: t.fg, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 4),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 120,
              height: 2,
              child: DecoratedBox(decoration: BoxDecoration(color: t.line)),
            ),
          ],
        ),
      ),
    );
  }
}
