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
| `WEB_BASE_URL` | `http://localhost:3002` | web client, used for share/verify links |
| `GOOGLE_SERVER_CLIENT_ID` | empty (button hidden) | Google sign-in |
| `APPLE_SIGN_IN` | `false` | Sign in with Apple (iOS) |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_VAPID_KEY` | empty (push off) | push notifications |

Android/iOS release steps and every key: [docs/BUILD.md](docs/BUILD.md).

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter build apk --dart-define=API_BASE_URL=https://api.example.org --dart-define=FLAVOR=prod
```

## Checks
`flutter analyze`, `flutter test`, `flutter build web` (on Windows delete `build/web` first if the build cannot overwrite files).
