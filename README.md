# MONO FX

Strictly black-and-white currency console, ported from the MONO FX web app to native Flutter.

## Features

- **Auth**: local mock sign up/sign in, demo, guest, account edit/delete, local reset
- **Converter**: live USD-base rates, cached/offline/fallback, manual rate override, expression keypad, swap, fee simulator, masked amounts tap-to-reveal, 7D trend chart
- **Basket**: multi-currency conversion targets (max 10), copy summary
- **History**: auto-log with dedupe/cap 100, search, restore, receipt view/copy/share, folder assignment, CSV export
- **Folders**: create/delete expense folders with currency/budget metadata
- **Alerts**: above/below rate alerts (max 20), evaluated on live refresh
- **Calculator**: classic expression mode + tip/split mode
- **Settings**: hide amounts, reduce motion, feedback, speak toggle, font scale, number format, precision, data saver, manual rate, export/import JSON, export CSV, PIN lock, reset/delete
- **Profile**: account summary and stats

## Tech

- Flutter / Dart
- Riverpod (`flutter_riverpod`) state management
- `shared_preferences` local persistence
- `http` for rates/assets/history APIs
- `share_plus`, `clipboard`, `url_launcher`

## Data sources

- Rates: `https://open.er-api.com/v6/latest/USD`
- Assets: `https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=usd`, `https://api.gold-api.com/price/XAU|XAG`
- 7D history: `https://api.frankfurter.dev/v1/{start}..{end}?from=X&to=Y` with `.app` fallback

## Run locally

```bash
flutter pub get
flutter run
```

## Build an app

### Android (APK/AAB)
```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk

flutter build appbundle --release
# output: build/app/outputs/bundle/release/app-release.aab
```

For Play Store, configure signing in `android/app/build.gradle.kts` and `android/key.properties`.

### iOS (macOS required)
```bash
flutter build ios --release
```
Then open `ios/Runner.xcworkspace` in Xcode for signing/archive.

### Web
```bash
flutter build web --release
# output: build/web
```

### Windows
```bash
flutter build windows --release
```

### macOS/Linux
```bash
flutter build macos --release
flutter build linux --release
```

## Quality checks

```bash
flutter analyze
flutter test
```

## Notes

- Auth is local/mock and stored on-device; not a production auth backend.
- Rates/assets/history are indicative and depend on third-party APIs.
- Some parity features are functional but can be polished further (native notifications, TTS/speech, PDF receipt, barcode visual, deeper animations).