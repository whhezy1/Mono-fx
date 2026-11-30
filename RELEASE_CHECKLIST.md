# MONO FX Release Checklist

## Automated / done in repo
- [x] App name: MONO FX
- [x] Version: `1.0.0+1` (`pubspec.yaml`)
- [x] Android package/app label: `com.monofx.app` / `MONO FX`
- [x] iOS bundle id/display name: `com.monofx.app` / `MONO FX`
- [x] Launcher icon + splash generated from `assets/icon.png`
- [x] Android release signing config reads `android/key.properties` (debug fallback for local builds)
- [x] Deep link scheme: `monofx://convert`
- [x] Permissions declared: INTERNET, ACCESS_NETWORK_STATE, POST_NOTIFICATIONS, RECORD_AUDIO
- [x] CI workflow: analyze, test, build APK artifact
- [x] Local verification: `flutter analyze` clean, `flutter test` passing

## Manual - required before store release
- [ ] **Final app identity**: change `com.monofx.app` to your own unique ID in Android (`android/app/build.gradle.kts`, Kotlin package), iOS (Xcode bundle identifier), and deep-link host if needed.
- [ ] **Android signing**: generate upload keystore and create `android/key.properties` from `android/key.properties.example`. Never commit keystore/passwords.
  ```bash
  keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  flutter build appbundle --release
  ```
- [ ] **iOS signing** (macOS): open `ios/Runner.xcworkspace` in Xcode, set Team, provisioning, capabilities, then Archive/Distribute.
- [ ] **Real-device QA**:
  - [ ] Install APK/TestFlight build on physical devices
  - [ ] Live rates refresh, offline/cached/fallback behavior
  - [ ] Rate alerts trigger + OS notification permission/behavior
  - [ ] Voice input mic permission and recognition
  - [ ] TTS "Speak results"
  - [ ] PDF/share/clipboard/file import-export
  - [ ] Deep link: `monofx://convert?from=USD&to=EUR&amount=100`
  - [ ] PIN lock, account reset/delete, data import validation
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