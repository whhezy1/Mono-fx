import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
      textDirection: TextDirection.ltr,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'SOMETHING WENT WRONG\n${details.exceptionAsString()}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black, fontSize: 14, height: 1.5),
          ),
        ),
      ),
    ),
  );

  runApp(const ProviderScope(child: MonoFxApp()));
}
