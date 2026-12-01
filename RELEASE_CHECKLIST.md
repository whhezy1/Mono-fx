# MONO FX Release Checklist

## Automated / done in repo
- [x] App name: MONO FX
- [x] Version: `1.2.0+3` (`pubspec.yaml`)
- [x] Android package/app label: `com.whhezy1.fx` / `MONO FX`
- [x] iOS bundle id/display name: `com.whhezy1.fx` / `MONO FX`
- [x] Launcher icon + splash generated from `assets/icon.png`
- [x] Android release signing config reads `android/key.properties` (debug fallback for local builds)
- [x] Deep link scheme: `monofx://convert`
- [x] Permissions declared: INTERNET, ACCESS_NETWORK_STATE, POST_NOTIFICATIONS, RECORD_AUDIO, USE_BIOMETRIC
- [x] iOS usage strings: microphone, speech recognition, Face ID
- [x] CI workflow: analyze, test, build debug APK, release APK and AAB artifacts
- [x] Final app identity: `com.whhezy1.fx` across Android/iOS
- [x] Local verification: `flutter analyze` clean, `flutter test` passing

## Manual - required before store release
- [ ] **Android signing**: generate upload keystore and create `android/key.properties` from `android/key.properties.example`. Never commit keystore/passwords.
  ```bash
  keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  flutter build appbundle --release
  ```
- [ ] **iOS signing** (macOS): open `ios/Runner.xcworkspace` in Xcode, set Team, provisioning, capabilities, then Archive/Distribute.
- [ ] **Real-device QA**:
  - [ ] Install APK/TestFlight build on physical devices
  - [ ] Live rates refresh (10s interval); no offline/cached/fallback — app requires live data
  - [ ] Rate alerts trigger + OS notification permission/behavior
  - [ ] Voice input mic permission and recognition
  - [ ] TTS "Speak results"
  - [ ] PDF/share/clipboard/file import-export
  - [ ] Deep link: `monofx://convert?from=USD&to=EUR&amount=100`
  - [ ] PIN lock, account reset/delete
  - [ ] Biometric opt-in after email sign-in, fingerprint/Face ID unlock, PIN fallback, future-launch lock
  - [ ] Accessibility/font scaling/reduce motion/safe areas
- [ ] **Store listings**: screenshots, description, privacy policy, support URL, content rating, data safety/privacy labels.
- [ ] **Upload**: Play Console `.aab`, App Store Connect/TestFlight archive.

## Commands
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
flutter build ios --release   # macOS
```