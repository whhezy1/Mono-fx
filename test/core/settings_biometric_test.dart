import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:mono_fx/core/models/settings.dart';

void main() {
  test('biometric settings round-trip through JSON', () {
    final s = UserSettings.defaults.copyWith(biometricOn: true, biometricPrompted: true);
    final restored = UserSettings.fromJson(jsonDecode(jsonEncode(s.toJson())));
    expect(restored.biometricOn, isTrue);
    expect(restored.biometricPrompted, isTrue);
  });

  test('legacy settings default biometric flags to off', () {
    final restored = UserSettings.fromJson({'passcodeOn': true});
    expect(restored.biometricOn, isFalse);
    expect(restored.biometricPrompted, isFalse);
  });
}
