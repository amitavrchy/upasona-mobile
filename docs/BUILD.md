# Building Upasona for Android and iOS

The app is verified in CI-like fashion with `flutter analyze`, `flutter test` and `flutter build web`.
Native builds need the platform SDKs below; nothing native-only is mocked away, but every
third-party key is optional and the matching feature hides itself when the key is absent.

## Prerequisites
- Flutter 3.50.x (Dart 3.14), `flutter doctor` clean for the target platform.
- Android: Android Studio or command-line tools, Android SDK 36, JDK 17.
- iOS: macOS with Xcode 26+, CocoaPods, an Apple developer team for signing.
- A reachable backend (`upasona-backend`, see its README). Phones cannot use `localhost`:
  use the emulator alias `http://10.0.2.2:3000`, your LAN IP, or the deployed API URL.

## Build-time values (`--dart-define`)
| Name | Required | Purpose |
|---|---|---|
| `API_BASE_URL` | yes for release | Backend base URL, e.g. `https://api.upasona.app` |
| `WEB_BASE_URL` | recommended | Public web client URL used in share links and certificate verify links |
| `FLAVOR` | no | `dev` (default), `staging`, `prod` |
| `GOOGLE_SERVER_CLIENT_ID` | for Google sign-in | OAuth **web** client id; the backend must accept the same id (`GOOGLE_CLIENT_IDS`) |
| `APPLE_SIGN_IN` | for Apple sign-in | `true` to show the button (iOS needs the capability, see below) |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID` | for push | Firebase app values; alternatively ship `google-services.json` / `GoogleService-Info.plist` |
| `FIREBASE_VAPID_KEY` | web push only | Web Push certificate key |

Keep them in a file that is not committed, e.g. `config/prod.json`, and pass `--dart-define-from-file=config/prod.json`.

Payment gateway keys (bKash, SSLCommerz, Stripe, Razorpay) live only on the backend; the app opens
the checkout URL the backend returns, so no payment secrets are compiled into the app.
The chatbot needs `ANTHROPIC_API_KEY` (and embedding keys) on the backend only.

## Android
1. Set the final application id: `android/app/build.gradle.kts` still uses the template id
   `com.softvence.org_management_app` (`namespace` + `applicationId`). Change both and move
   `MainActivity.kt` to the matching package folder before the first store upload.
2. Signing: create `android/key.properties` (not committed) and a keystore, then reference them
   in `signingConfigs` for the `release` build type (see flutter.dev "Build and release an Android app").
3. Push: in Firebase add an Android app with the final id, then either pass the `FIREBASE_*`
   defines or put `google-services.json` in `android/app/` and apply the
   `com.google.gms.google-services` Gradle plugin.
4. Google sign-in: create an Android OAuth client with the release SHA-1 in the same Google
   Cloud project as the web client used for `GOOGLE_SERVER_CLIENT_ID`.
5. Build:
   ```bash
   flutter build appbundle --release --dart-define-from-file=config/prod.json
   flutter build apk --release --dart-define-from-file=config/prod.json   # side-load
   ```
Permissions already declared: internet, notifications (Android 13+ runtime prompt), exact alarms
(user enables in system settings on Android 12+), boot completed (reschedules reminders),
foreground media playback (bhajan/audio), microphone (Sanskrit pronunciation), location (temples nearby).

## iOS
1. Open `ios/Runner.xcworkspace`, set the bundle id (template: `com.softvence.orgManagementApp`)
   and your signing team.
2. Capabilities: Push Notifications, Background Modes (audio, remote notifications),
   Sign in with Apple (only if `APPLE_SIGN_IN=true`).
3. Push: upload an APNs key to Firebase, add an iOS app there, and pass the `FIREBASE_*` defines
   or add `GoogleService-Info.plist` to Runner.
4. Google sign-in: create an iOS OAuth client and add its reversed client id as a URL scheme
   (`CFBundleURLTypes`) plus `GIDClientID` in `Info.plist`.
5. Build:
   ```bash
   cd ios && pod install && cd ..
   flutter build ipa --release --dart-define-from-file=config/prod.json
   ```
Usage descriptions already present: microphone, location when in use.

## Behaviour without keys
| Missing | Effect |
|---|---|
| Firebase | Push registration skipped; reminders still fire from local notifications |
| Google / Apple | Those sign-in buttons are hidden; email/SMS OTP works |
| Backend payment keys | Donation checkout shows the backend error; other features unaffected |
| Backend Anthropic key | Chat answers with the "not found" message |
