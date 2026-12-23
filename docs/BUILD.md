# Building Upasona for Android and iOS

CI (`.github/workflows/ci.yml`) runs `flutter analyze`, `flutter test`, a debug APK build and, on
`main`, an iOS simulator build (app + home-screen widget extension).
Native builds need the platform SDKs below; nothing native-only is mocked away, but every
third-party key is optional and the matching feature hides itself when the key is absent.

## Prerequisites
- Flutter 3.50.x (Dart 3.14), `flutter doctor` clean for the target platform.
- Android: Android Studio or command-line tools, Android SDK platform 37 (`compileSdk`; some
  plugins need it), JDK 17.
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

There is no payment gateway and so no payment keys: donors and members send money to the
organisation's own bKash, Nagad or bank account (set in the admin panel) and enter the transaction
ID, and a moderator checks it in the app under Songothon → Payments to review.
The chatbot needs `ANTHROPIC_API_KEY` (and embedding keys) on the backend only.

## Android
1. Set the final application id: `android/app/build.gradle.kts` still uses the template id
   `com.softvence.org_management_app` (`namespace` + `applicationId`). Change both and move
   `MainActivity.kt` and `UpasonaWidgetProvider.kt` to the matching package folder before the
   first store upload; also update `_androidProvider` in `lib/core/home_widget/home_widget_sync.dart`.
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
(user enables in system settings on Android 12+), full-screen intent (upasona alarm over the lock
screen; Play Console declaration needed, see [STORE_COMPLIANCE.md](STORE_COMPLIANCE.md)),
boot completed (reschedules reminders and widget updates),
foreground media playback (bhajan/audio), microphone (Sanskrit pronunciation), location (temples nearby).

## iOS
1. Open `ios/Runner.xcworkspace`, set the bundle id (template: `com.softvence.orgManagementApp`)
   and your signing team.
2. Capabilities: Push Notifications, Background Modes (audio, remote notifications),
   Time Sensitive Notifications, App Groups (`group.com.softvence.upasona`, on **both** Runner and
   UpasonaWidget), Sign in with Apple (only if `APPLE_SIGN_IN=true`). The entitlements files
   (`Runner/Runner.entitlements`, `UpasonaWidget/UpasonaWidget.entitlements`) already list the
   app group and time-sensitive; with automatic signing Xcode registers them for your team.
   If you rename the bundle id, the widget's id must stay `<app id>.UpasonaWidget`.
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

## The organisation app (second app)
The same code builds two apps that install side by side:

| | Entry point | Android id / name | What it shows |
|---|---|---|---|
| Main app | `lib/main.dart` | `com.softvence.org_management_app` / Upasona | Upasona's own content, unchanged |
| Organisation app | `lib/main_tenant.dart` | per organisation (`UPASONA_APP_ID` / `UPASONA_APP_NAME`) | One organisation's own data, name, colours, logo and features |

Each organisation is created in the admin panel (Organisations → New). It has its own users,
content, members, donations and so on (a separate database schema on the server). Name, title,
tagline, about text, logo, colour, contact details and which features are on are all set there
and loaded by the app at start, so changing them needs no new build. A paused organisation's app
shows a notice with its contact details.

Two ways to ship it:
- **One app per organisation** (its own name and package on the store):
  `API_BASE_URL=https://api.example.org tool/tenant_build.sh <code> appbundle`.
  The script reads the name and Android package set under "Own app build" in the admin panel
  (`GET /tenants/<code>/build`) and bakes in the code (`--dart-define=TENANT_CODE=<code>`).
- **One shared organisation app**: `tool/tenant_build.sh --shared appbundle`. People enter their
  organisation's code once (or find it by name, if the organisation is listed) and can switch
  from "About us" (switching signs out and clears that organisation's data on the phone).

Pass the other values as usual with `DEFINES=config/prod.json`. Notes:
- **Android**: `UPASONA_APP_ID`/`UPASONA_APP_NAME` (environment or `-P`) set `applicationId` and the launcher
  label; without them the main app's are used. The launcher icon is the main app's: replace
  `android/app/src/main/res/mipmap-*` with the organisation's (the script prints its icon URL).
- **Push**: register each organisation app's package in Firebase and pass its `FIREBASE_APP_ID`
  (and the rest) for that build; without it the app works without push notifications.
- **iOS**: set the organisation's bundle id (`PRODUCT_BUNDLE_IDENTIFIER`, also the widget
  extension's `.UpasonaWidget` suffix) and display name (`CFBundleDisplayName`) in Xcode or a
  per-organisation xcconfig, then `tool/tenant_build.sh <code> ipa`.

Staff (moderators and admins the organisation allows) get "Message people" under More: pick
members, people with dues, people waiting for approval or staff, write or pick a template, and
tap a person — the phone's SMS app or WhatsApp opens with the number and text filled in, and they
press send. A text with no personal placeholders can go as one group SMS. No SMS or WhatsApp API
is used; the server only logs what was opened. The same screen works in the main app for its staff.

## Home-screen widget
Shows the next (or open) upasona with a live countdown, whether morning and evening are done
today, and the daily mantra. The app writes the data whenever Today is shown
(`lib/core/home_widget/home_widget_sync.dart`); the widget works out the phase on its own clock.
- Android: `UpasonaWidgetProvider.kt`, `res/layout/upasona_widget.xml`. Redraws at each slot
  start/end (scheduled by the app via `HomeWidgetScheduledUpdateReceiver`) and every 30 minutes.
- iOS: WidgetKit extension `ios/UpasonaWidget` (small and medium), reading the app group
  `group.com.softvence.upasona`; its timeline has an entry at each slot start/end.

## Alarm sounds
`conch`, `bell`, `temple_bell`, `flute`, `om` (12 s each, synthesized for this app, no third-party
audio) live in `android/app/src/main/res/raw/*.m4a` and `ios/Runner/Sounds/*.caf`. The names match
`UPASONA_SOUNDS` on the backend. Android gives each sound its own notification channel
(`upasona_alarm_<sound>`), because a channel's sound can't change after it is created. iOS plays
custom sounds only up to 30 seconds. `res/raw/keep.xml` stops release builds from shrinking them away.

## Behaviour without keys
| Missing | Effect |
|---|---|
| Firebase | Push registration skipped; reminders still fire from local notifications |
| Google / Apple | Those sign-in buttons are hidden; email/SMS OTP works |
| Backend payment keys | Donation checkout shows the backend error; other features unaffected |
| Backend Anthropic key | Chat answers with the "not found" message |

Store review notes (alarms, notifications, full-screen intent, battery, kids, account deletion):
[STORE_COMPLIANCE.md](STORE_COMPLIANCE.md).
