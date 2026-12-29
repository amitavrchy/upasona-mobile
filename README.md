# Daily Vedic Life mobile

Daily Vedic Life by Bangladesh Agniveer (repo and Dart package keep the internal name `upasona`).
Flutter 3.50 / Dart 3.14 app for Android and iOS (web build for verification).
Signing in (email OTP; a new address gets an account on its first code) is required before anything else opens.
Brand assets: `assets/images/dvl_logo.png` (from upasona-admin `public/logo.svg`) and `assets/images/agniveer_logo.jpg`.

## Structure
- `lib/main.dart` boots a Riverpod `ProviderScope` and `UpasonaApp` (`lib/app`): the main app.
- `lib/main_tenant.dart` boots the organisation app (second app; name, look and features per
  organisation from the admin panel). Build it with `tool/tenant_build.sh`; see
  [docs/BUILD.md](docs/BUILD.md#the-organisation-app-second-app).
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
| `TENANT_CODE` | empty | organisation app only: the organisation it is built for (empty = people enter a code) |

Android/iOS release steps and every key: [docs/BUILD.md](docs/BUILD.md).

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter build apk --dart-define=API_BASE_URL=https://api.example.org --dart-define=FLAVOR=prod
# the organisation app, for one organisation or shared
API_BASE_URL=https://api.example.org tool/tenant_build.sh dhaka-mandir apk
API_BASE_URL=https://api.example.org tool/tenant_build.sh --shared apk
```

## Checks
`flutter analyze`, `flutter test`, `flutter build web` (on Windows delete `build/web` first if the build cannot overwrite files).
