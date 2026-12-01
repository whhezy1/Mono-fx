import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mono_fx/app.dart';
import 'package:mono_fx/screens/shell/app_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('de_DE');
  });

  testWidgets('created account reaches converter shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MonoFxApp()));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('CREATE ACCOUNT').last);
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(0), 'Test User');
    await tester.enterText(find.byType(TextField).at(1), 'test@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'password1');
    await tester.tap(find.text('CREATE ACCOUNT').last);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text('CONVERTER'), findsNothing); // drawer is closed
    expect(find.textContaining('S CONSOLE'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
