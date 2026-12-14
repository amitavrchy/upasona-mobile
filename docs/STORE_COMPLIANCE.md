# Store compliance: alarms, notifications and related policies

How the app meets the Google Play and App Store rules that matter most for a twice-daily alarm
app, and what to declare at submission. Re-check the linked policies before each release: both
stores change them often.

## Google Play

### Exact alarms
- The app declares `SCHEDULE_EXACT_ALARM`, not `USE_EXACT_ALARM`. Play allows
  `USE_EXACT_ALARM` only for apps whose core function is an alarm clock or calendar, and asks for
  a declaration. `SCHEDULE_EXACT_ALARM` is a special access the user grants.
- On Android 14+ it is off by default for new installs. The app checks it
  (`canScheduleExactNotifications`), explains why on Settings → "Alarm reliability", and opens the
  system page on request. Without it, alarms still fire, but inexactly
  (`AndroidScheduleMode.inexactAllowWhileIdle`).
- If you decide the app qualifies as an alarm app, add `USE_EXACT_ALARM` for API 33+ (keep
  `SCHEDULE_EXACT_ALARM` with `android:maxSdkVersion="32"`) and fill in the Play Console
  declaration. Keep the current setup unless that review is done.

### Full-screen intent (`USE_FULL_SCREEN_INTENT`)
- Used only for the main morning/evening upasona alarm (`ScheduledReminder.alarm`), so it can show
  over the lock screen. Pre-reminders, nudges and every other notification are ordinary.
- From Android 14, Play grants this permission by default only to apps whose core function is
  calling or alarms. Fill in the **Full-screen intent** declaration in Play Console (App content)
  and describe it as user-scheduled prayer alarms.
- If the permission is denied, Android shows the alarm as a high-priority heads-up notification.
  The Alarm reliability screen links to the system setting
  (`requestFullScreenIntentPermission`).

### Notifications
- Android 13+: `POST_NOTIFICATIONS` is requested at runtime, after onboarding explains why.
- Channels: `upasona_reminders`, `festivals`, `general`, and one `upasona_alarm_<sound>` per alarm
  sound. Users can mute each channel in system settings.
- Alarm notifications use `AudioAttributesUsage.alarm` and `FLAG_INSISTENT`, so the sound repeats
  until the user opens or dismisses the alarm, like a clock alarm. It is never used for marketing.
- The server enforces the user's notification preferences: categories, quiet hours, delivery
  windows and a daily cap. Campaign pushes respect them too.

### Battery optimization
- The app does **not** declare `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`. Play restricts it to a
  few use cases and asks for justification.
- Instead, the Alarm reliability screen shows the exemption status
  (`Permission.ignoreBatteryOptimizations.status`) and step-by-step guidance for common phone
  makers (Samsung, Xiaomi, Oppo/Vivo/Realme, Huawei). It also opens the app's settings page.

### Other declarations
- **Foreground service type `mediaPlayback`**: background bhajan/scripture audio (audio_service).
  Declare it in Play Console with a short video of playback continuing with the screen off.
- **Microphone (`RECORD_AUDIO`)**: Sanskrit pronunciation practice only, recorded when the user
  taps record.
- **Location (coarse/fine, foreground only)**: "temples near me" and panjika coordinates. No
  background location.
- **Boot completed**: reschedules local reminders and widget updates after a restart.
- **Data safety form**: account email/phone and name, practice history (encrypted at rest on the
  server), optional analytics only with consent, crash/diagnostics as configured. Users can export
  and delete all data in the app (Profile → My data / Delete account).
- **Kids section**: the app is not in the "Designed for Families" program. The kids corner's
  settings sit behind a parental gate (arithmetic challenge or PIN). If you ever target children in
  the Play target-audience form, first review the kids screens for external links and data use.

## App Store

### Alarms are local notifications
- iOS has no public alarm-clock API for third-party apps. Upasona alarms are scheduled
  `UNNotificationRequest`s with a custom sound. The in-app Alarm reliability screen states the
  limits plainly (guideline 2.3, accurate metadata): the sound plays once for at most 30 seconds,
  the silent switch mutes it, and at most 64 notifications can be pending. That is why the app
  schedules one week ahead.
- Custom sounds are `.caf` files of 12 s, under the 30 s limit (`ios/Runner/Sounds`).
- **Time Sensitive** (`com.apple.developer.usernotifications.time-sensitive`): used only for the
  upasona alarm the user scheduled, never for promotions (guideline 4.5.4). Critical Alerts are
  **not** used: they need a separate Apple entitlement that prayer reminders do not qualify for.
- Pushes from the server are a backup only. Marketing pushes need explicit opt-in (the
  "Announcements" category in notification preferences) and can be turned off there.

### Background audio
- `UIBackgroundModes: audio` is used only for playing bhajans, mantras and recitations the user
  started (guideline 2.5.4). It is not used to keep the app alive for alarms.

### Account, sign-in and privacy
- In-app account deletion: Profile → Delete account (guideline 5.1.1(v)). It deletes the account
  and its data on the server.
- Data export: Profile → My data.
- Sign in with Apple must be offered whenever Google sign-in is (guideline 4.8): build with
  `APPLE_SIGN_IN=true` when `GOOGLE_SERVER_CLIENT_ID` is set.
- Privacy nutrition labels: same data as the Play data safety form above. No tracking (no IDFA,
  no ATT prompt).
- Usage descriptions present: microphone (pronunciation practice) and location when in use
  (temples nearby).

### Home-screen widget
- WidgetKit extension `UpasonaWidget`. It reads only the app group data the app wrote (next
  upasona time, today's status, daily mantra). It makes no network requests and shows no ads.

### Kids
- The app is not in the Kids category (guideline 1.3 applies only to that category). The kids
  corner's settings sit behind a parental gate. Review its screens for external links and
  purchases before ever choosing the Kids category.

## Checklist before submitting
- [ ] Final application id / bundle id set; the widget's bundle id is `<app id>.UpasonaWidget`.
- [ ] Play Console: full-screen intent declaration, foreground service (media playback)
      declaration, data safety form, content rating questionnaire.
- [ ] App Store Connect: privacy labels, review notes explaining the alarm screen and the
      Time Sensitive use, a demo account (email OTP; give the reviewer a fixed code via
      `OTP_DEV_CODE` on a review backend only, never in production).
- [ ] Test the alarm on a locked phone: Android 14+ with and without full-screen permission and
      with battery optimization on; iPhone in silent mode and in a Focus mode.
