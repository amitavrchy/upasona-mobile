# Upasona mobile

Flutter 3.50 / Dart 3.14 app for Android and iOS (web build for verification).

## Structure
- `lib/main.dart` boots a Riverpod `ProviderScope` and `UpasonaApp` (`lib/app`).
- `lib/app` app widget, theme, `go_router` routes (`router.dart`).
- `lib/core` shared code (config, data layer, storage, i18n).
- `lib/features/<feature>` one folder per product feature (screens, providers, widgets).

## Configuration (`--dart-define`)
| Name | Default | Notes |
|---|---|---|
| `API_BASE_URL` | Android emulator `http://10.0.2.2:3000`, otherwise `http://localhost:3000` | backend base URL |
| `FLAVOR` | `dev` | `dev`, `staging` or `prod` |

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter build apk --dart-define=API_BASE_URL=https://api.example.org --dart-define=FLAVOR=prod
```

## Checks
`flutter analyze`, `flutter test`, `flutter build web` (on Windows delete `build/web` first if the build cannot overwrite files).
