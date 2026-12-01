# MONO FX (Flutter)

Strict black-and-white currency console, ported from the MONO FX web app to a native Flutter app.

## What’s included

- **Auth (local/mock)**: sign up, sign in, demo, guest, account edit, delete account, local reset
- **Converter**: live USD-base rates, cached/offline/fallback, manual rate override, expression keypad, swap, fee simulator, masked amounts tap-to-reveal, 7D trend chart
- **Basket**: multi-currency conversion (max 10 targets), copy summary
- **History**: auto-log with dedupe/cap 100, search, restore, receipt view/copy/share, folder assignment, CSV export
- **Folders**: create/delete expense folders with currency/budget metadata
- **Alerts**: above/below rate alerts (max 20), evaluated on live refresh
- **Calculator**: classic expression mode + tip/split mode
- **Settings**: hide amounts, reduce motion, feedback, font scale, number format, precision, data saver, manual rate, export/import JSON, export CSV, PIN lock, reset/delete
- **Profile**: account summary and stats

## Tech

- Flutter / Dart
- Riverpod (`flutter_riverpod`)
- `shared_preferences` for on-device persistence
- `http` for rates/assets/history APIs
- `share_plus`, `url_launcher`

## Data sources

- Rates: `https://open.er-api.com/v6/latest/USD`
- Assets: `https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=usd`, `https://api.gold-api.com/price/XAU|XAG`
- 7D history: `https://api.frankfurter.dev/v1/{start}..{end}?from=X&to=Y` with `.app` fallback

> Rates/assets/history are indicative and depend on third-party APIs. Auth is local/mock (on-device), not a production backend.

## Run locally

```bash
flutter pub get
flutter run
```

## Make it an app (build/package)

### 1) Prerequisites

- Flutter SDK installed (`flutter doctor`)
- Android: Android Studio / Android SDK + JDK 17
- iOS: macOS + Xcode + CocoaPods (for iOS builds)
- Desktop: platform toolchains enabled in Flutter (`flutter config --enable-windows-desktop` etc.)

### 2) App identity (already configured)

- App name: **MONO FX**
- Android package: `com.whhezy1.fx`
- iOS bundle id: `com.whhezy1.fx`
- Version: `pubspec.yaml` → `version: 1.1.0+2` (`versionName+versionCode` for Android/iOS)

Package/bundle ID is set to `com.whhezy1.fx`. Keep this stable after release.

### 3) Android APK (install directly on device)

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Output:

- `build/app/outputs/flutter-apk/app-release.apk`

Install on a connected Android device:

```bash
flutter install --release
# or
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### 4) Android App Bundle (Play Store)

Create a signing key (once):

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (do **not** commit it):

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<absolute-path-to-upload-keystore.jks>
```

See `android/key.properties.example`. `android/app/build.gradle.kts` automatically uses this for release when present; otherwise it falls back to debug signing for local builds.

Build:

```bash
flutter build appbundle --release
```

Output:

- `build/app/outputs/bundle/release/app-release.aab`

Upload the `.aab` in Google Play Console.

### 5) iOS app (App Store / TestFlight, macOS required)

```bash
flutter pub get
flutter build ios --release
```

Then open `ios/Runner.xcworkspace` in Xcode:

1. Select Runner target → Signing & Capabilities
2. Set your Team and confirm Bundle Identifier
3. Product → Archive
4. Distribute via Organizer (TestFlight/App Store)

### 6) Web build

```bash
flutter build web --release
```

Output: `build/web` (deploy to any static host).

### 7) Desktop builds

```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

## Push to your own Git repo

This project is a local git repo with no remote configured. To push it:

```bash
# create a repo on GitHub/GitLab first, then:
git remote add origin <your-repo-url>
git branch -M main   # optional, if you prefer main
git push -u origin main
```

If you keep `master`:

```bash
git remote add origin <your-repo-url>
git push -u origin master
```

## Quality checks

```bash
flutter analyze
flutter test
```

## Known polish / parity gaps

- Local push notifications for fired alerts
- Speech-to-text / TTS
- PDF/print receipt and barcode visual
- File picker save/open for import/export
- Deep-link share targets
- Pixel-perfect animation/motion/accessibility QA across devices
- Widget/golden/integration tests and CI release pipeline
