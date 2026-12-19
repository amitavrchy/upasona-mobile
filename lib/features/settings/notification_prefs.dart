import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// Server categories (NOTIFICATION_CATEGORIES in the API). A missing key means "on".
const notificationCategories = [
  'upasona',
  'upasona_pre_reminder',
  'missed_nudge',
  'daily_mantra',
  'night_mantra',
  'study_reminder',
  'sanskrit',
  'quiz',
  'festival',
  'community',
  'sadhay',
  'onusthan',
  'pandit_booking',
  'donation',
  'donation_appeal',
  'membership',
  'campaign',
];

String categoryName(AppLocalizations l, String c) => switch (c) {
      'upasona' => l.catUpasona,
      'upasona_pre_reminder' => l.catPreReminder,
      'missed_nudge' => l.catMissedNudge,
      'daily_mantra' => l.catDailyMantra,
      'night_mantra' => l.catNightMantra,
      'sadhay' => l.catSadhay,
      'onusthan' => l.catOnusthan,
      'study_reminder' => l.catStudy,
      'sanskrit' => l.catSanskrit,
      'quiz' => l.catQuiz,
      'festival' => l.catFestival,
      'community' => l.catCommunity,
      'pandit_booking' => l.catPandit,
      'donation' => l.catDonation,
      'donation_appeal' => l.catDonationAppeal,
      'membership' => l.catMembership,
      _ => l.catCampaign,
    };

/// "07:00:00" → "07:00"; anything else → null.
String? hhmm(Object? v) {
  final m = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)').firstMatch(v is String ? v : '');
  return m == null ? null : '${m[1]}:${m[2]}';
}

typedef TimeWindow = ({String start, String end});

/// `GET/PUT /notifications/prefs`.
class NotificationPrefs {
  const NotificationPrefs({
    this.pushEnabled = true,
    this.emailEnabled = true,
    this.categories = const {},
    this.quietStart,
    this.quietEnd,
    this.windows = const [],
    this.dailyMantraTime,
    this.nightMantraTime,
    this.studyReminderTime,
    this.maxPerDay = 6,
  });
  final bool pushEnabled, emailEnabled;
  final Map<String, bool> categories;
  final String? quietStart, quietEnd, dailyMantraTime, nightMantraTime, studyReminderTime;
  final List<TimeWindow> windows;
  final int maxPerDay;

  bool on(String c) => categories[c] != false;

  factory NotificationPrefs.fromJson(Map<String, dynamic> j) => NotificationPrefs(
        pushEnabled: j['pushEnabled'] as bool? ?? true,
        emailEnabled: j['emailEnabled'] as bool? ?? true,
        categories: {for (final e in ((j['categories'] as Map?) ?? const {}).entries) '${e.key}': e.value == true},
        quietStart: hhmm(j['quietHoursStart']),
        quietEnd: hhmm(j['quietHoursEnd']),
        windows: [
          for (final w in (j['windows'] as List? ?? const []))
            if (hhmm((w as Map)['start']) case final s?)
              if (hhmm(w['end']) case final e?) (start: s, end: e),
        ],
        dailyMantraTime: hhmm(j['dailyMantraTime']),
        nightMantraTime: hhmm(j['nightMantraTime']),
        studyReminderTime: hhmm(j['studyReminderTime']),
        maxPerDay: (j['maxPerDay'] as num?)?.toInt() ?? 6,
      );

  /// Body for PUT: half-filled quiet hours dropped, empty windows dropped, max clamped.
  Map<String, dynamic> toJson() {
    final quiet = quietStart != null && quietEnd != null && quietStart != quietEnd;
    return {
      'pushEnabled': pushEnabled,
      'emailEnabled': emailEnabled,
      'categories': {for (final c in notificationCategories) c: on(c)},
      'quietHoursStart': quiet ? quietStart : null,
      'quietHoursEnd': quiet ? quietEnd : null,
      'windows': [for (final w in windows.where((w) => w.start != w.end).take(6)) {'start': w.start, 'end': w.end}],
      'dailyMantraTime': dailyMantraTime,
      'nightMantraTime': nightMantraTime,
      'studyReminderTime': studyReminderTime,
      'maxPerDay': maxPerDay.clamp(1, 30),
    };
  }

  NotificationPrefs copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    Map<String, bool>? categories,
    (String?, String?)? quiet,
    List<TimeWindow>? windows,
    (String?,)? dailyMantraTime,
    (String?,)? nightMantraTime,
    (String?,)? studyReminderTime,
    int? maxPerDay,
  }) =>
      NotificationPrefs(
        pushEnabled: pushEnabled ?? this.pushEnabled,
        emailEnabled: emailEnabled ?? this.emailEnabled,
        categories: categories ?? this.categories,
        quietStart: quiet == null ? quietStart : quiet.$1,
        quietEnd: quiet == null ? quietEnd : quiet.$2,
        windows: windows ?? this.windows,
        dailyMantraTime: dailyMantraTime == null ? this.dailyMantraTime : dailyMantraTime.$1,
        nightMantraTime: nightMantraTime == null ? this.nightMantraTime : nightMantraTime.$1,
        studyReminderTime: studyReminderTime == null ? this.studyReminderTime : studyReminderTime.$1,
        maxPerDay: maxPerDay ?? this.maxPerDay,
      );
}

final notificationPrefsProvider = FutureProvider.autoDispose<NotificationPrefs>(
  (ref) async => NotificationPrefs.fromJson(await ref.watch(apiClientProvider).get<Map<String, dynamic>>('/notifications/prefs')),
);

/// /settings/notifications — the notification preferences center.
class NotificationPrefsScreen extends ConsumerStatefulWidget {
  const NotificationPrefsScreen({super.key});
  @override
  ConsumerState<NotificationPrefsScreen> createState() => _NotificationPrefsScreenState();
}

class _NotificationPrefsScreenState extends ConsumerState<NotificationPrefsScreen> {
  NotificationPrefs? _draft;
  bool _saving = false;

  void _set(NotificationPrefs p) => setState(() => _draft = p);

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final j = await ref.read(apiClientProvider).put<Map<String, dynamic>>('/notifications/prefs', body: _draft!.toJson());
      if (!mounted) return;
      setState(() => _draft = NotificationPrefs.fromJson(j));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.saved)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<String?> _pickTime(String? current) async {
    final parts = (current ?? '07:00').split(':');
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])));
    if (t == null) return null;
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final async = ref.watch(notificationPrefsProvider);
    final p = _draft ?? async.value;
    Widget header(String text) => Padding(padding: const EdgeInsets.fromLTRB(0, 24, 0, 8), child: Semantics(header: true, child: Text(text, style: t.titleSmall)));
    Widget timeTile({Key? key, required String title, required String? value, required ValueChanged<String?> onChanged, bool clearable = true}) => ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(value ?? l.notSet),
          onTap: () async {
            final v = await _pickTime(value);
            if (v != null) onChanged(v);
          },
          trailing: clearable && value != null ? IconButton(tooltip: l.clear, icon: const Icon(Icons.close), onPressed: () => onChanged(null)) : const Icon(Icons.schedule),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.notificationPrefs)),
      body: p == null
          ? (async.hasError
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(errorMessage(context, async.error!), textAlign: TextAlign.center)))
              : Center(child: CircularProgressIndicator(semanticsLabel: l.loading)))
          : ListView(padding: const EdgeInsets.only(bottom: 32), children: [
              ContentWidth(
                maxWidth: 640,
                child: Column(crossAxisAlignment: .stretch, children: [
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.pushEnabled), value: p.pushEnabled, onChanged: (v) => _set(p.copyWith(pushEnabled: v))),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.emailEnabled), value: p.emailEnabled, onChanged: (v) => _set(p.copyWith(emailEnabled: v))),
                  header(l.notifCategories),
                  for (final c in notificationCategories)
                    SwitchListTile(
                      key: Key('cat-$c'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(categoryName(l, c)),
                      value: p.on(c),
                      onChanged: p.pushEnabled ? (v) => _set(p.copyWith(categories: {...p.categories, c: v})) : null,
                    ),
                  header(l.quietHours),
                  Text(l.quietHoursHelp, style: t.bodySmall),
                  timeTile(key: const Key('quiet-start'), title: l.quietStart, value: p.quietStart, onChanged: (v) => _set(p.copyWith(quiet: (v, v == null ? null : p.quietEnd)))),
                  timeTile(key: const Key('quiet-end'), title: l.quietEnd, value: p.quietEnd, onChanged: (v) => _set(p.copyWith(quiet: (v == null ? null : p.quietStart, v)))),
                  header(l.deliveryWindows),
                  Text(l.deliveryWindowsHelp, style: t.bodySmall),
                  for (var i = 0; i < p.windows.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: Text('${p.windows[i].start} – ${p.windows[i].end}'),
                      trailing: IconButton(
                        tooltip: l.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _set(p.copyWith(windows: [...p.windows]..removeAt(i))),
                      ),
                    ),
                  if (p.windows.length < 6)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: Text(l.addWindow),
                        onPressed: () async {
                          final s = await _pickTime('07:00');
                          if (s == null || !mounted) return;
                          final e = await _pickTime('21:00');
                          if (e == null || e == s) return;
                          _set(p.copyWith(windows: [...p.windows, (start: s, end: e)]));
                        },
                      ),
                    ),
                  header(l.scheduledPushes),
                  timeTile(key: const Key('mantra-time'), title: l.dailyMantraTime, value: p.dailyMantraTime, onChanged: (v) => _set(p.copyWith(dailyMantraTime: (v,)))),
                  timeTile(key: const Key('night-mantra-time'), title: l.nightMantraTime, value: p.nightMantraTime, onChanged: (v) => _set(p.copyWith(nightMantraTime: (v,)))),
                  timeTile(title: l.studyReminderTime, value: p.studyReminderTime, onChanged: (v) => _set(p.copyWith(studyReminderTime: (v,)))),
                  header(l.maxPerDay(p.maxPerDay)),
                  Slider(
                    value: p.maxPerDay.toDouble().clamp(1, 30),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    label: '${p.maxPerDay}',
                    onChanged: (v) => _set(p.copyWith(maxPerDay: v.round())),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(key: const Key('save-prefs'), onPressed: _draft == null || _saving ? null : _save, child: Text(l.save)),
                ]),
              ),
            ]),
    );
  }
}
