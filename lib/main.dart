import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('en_US');
  await initializeDateFormatting('de_DE');
  Intl.defaultLocale = 'en_US';

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('MONO FX Flutter error: ${details.exceptionAsString()}\n${details.stack}');
  };
  ui.PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('MONO FX platform error: $error\n$stack');
    return true;
  };
  ErrorWidget.builder = (details) => Material(
    color: Colors.white,
    child: Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'ERROR\n${details.exceptionAsString().split('\n').first}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black, fontSize: 14, height: 1.5),
          ),
        ),
      ),
    ),
  );

  runApp(const ProviderScope(child: MonoFxApp()));
}
