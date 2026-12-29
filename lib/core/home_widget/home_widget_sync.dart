import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../features/daily/daily.dart';
import '../../features/upasona/upasona_data.dart';
import '../../features/upasona/upasona_models.dart';
import '../../features/upasona/upasona_status.dart';
import '../../features/upasona/upasona_widgets.dart' show slotTitle;
import '../../l10n/app_localizations.dart';
import '../settings/settings.dart';

/// App group shared with the iOS widget extension (also set in both entitlements files).
const homeWidgetAppGroup = 'group.com.softvence.upasona';
const _androidProvider = 'com.softvence.org_management_app.UpasonaWidgetProvider';
const _iosKind = 'UpasonaWidget';

/// Writes the values the native home-screen widgets read, then asks them to redraw.
abstract class HomeWidgetBridge {
  /// [refreshAt]: moments the widget's phase changes (a slot opens or closes). Android redraws
  /// then; iOS builds its timeline from the same times in [data].
  Future<void> publish(Map<String, Object?> data, {List<DateTime> refreshAt = const []});
}

class PluginHomeWidget implements HomeWidgetBridge {
  bool _grouped = false;

  @override
  Future<void> publish(Map<String, Object?> data, {List<DateTime> refreshAt = const []}) async {
    try {
      if (!_grouped && defaultTargetPlatform == TargetPlatform.iOS) {
        await HomeWidget.setAppGroupId(homeWidgetAppGroup);
        _grouped = true;
      }
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<Object>(e.key, e.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: _androidProvider, iOSName: _iosKind);
      if (defaultTargetPlatform == TargetPlatform.android) {
        final now = clock.now();
        await HomeWidget.scheduleWidgetUpdates([for (final t in refreshAt) if (t.isAfter(now)) t], qualifiedAndroidName: _androidProvider);
      }
    } catch (e) {
      debugPrint('home widget: $e');
    }
  }
}

/// Test double and the no-op for web/desktop.
class MemoryHomeWidget implements HomeWidgetBridge {
  Map<String, Object?> last = const {};
  List<DateTime> refreshAt = const [];
  int publishes = 0;

  @override
  Future<void> publish(Map<String, Object?> data, {List<DateTime> refreshAt = const []}) async {
    last = data;
    this.refreshAt = refreshAt;
    publishes++;
  }
}

final homeWidgetProvider = Provider<HomeWidgetBridge>((ref) {
  final mobile = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  return mobile ? PluginHomeWidget() : MemoryHomeWidget();
});

/// Epoch milliseconds as a string ("0" = none). Strings because the plugin stores small and large
/// integers as different Android preference types, which the widget would then read wrongly.
String _ms(DateTime? t) => '${t?.millisecondsSinceEpoch ?? 0}';

/// Everything the widgets show. The native side picks the phase from the times on its own clock,
/// so the widget stays right between app launches.
Map<String, Object?> homeWidgetData({
  required AppLocalizations l,
  required String lang,
  UpasonaToday? today,
  ({Slot slot, DateTime at})? next,
  DailyEntry? daily,
}) {
  TodaySlot? slot(Slot s) => today?.slots.where((x) => x.slot == s).firstOrNull;
  Map<String, Object?> slotData(String p, Slot s) {
    final x = slot(s);
    final e = x?.schedule;
    return {
      '${p}_label': slotTitle(l, s),
      '${p}_start': _ms(e?.startsAt),
      '${p}_end': _ms(e?.startsAt.add(Duration(minutes: e.windowMinutes))),
      '${p}_done': x != null && slotDone(x),
    };
  }

  return {
    'title': l.upasonaStatusTitle,
    'date': today?.date ?? '',
    ...slotData('m', Slot.morning),
    ...slotData('e', Slot.evening),
    'next_label': next == null ? '' : slotTitle(l, next.slot),
    'next_start': _ms(next?.at),
    'lbl_starts_in': l.widgetStartsIn,
    'lbl_ends_in': l.widgetEndsIn,
    'lbl_all_done': l.statusAllDone,
    'lbl_day_over': l.statusDayOver,
    'lbl_done': l.statusDone,
    'lbl_pending': l.statusPending,
    'lbl_none': l.statusNoSchedule,
    'mantra': daily?.mantra?.sanskrit ?? '',
    'mantra_meaning': daily?.mantra?.meaning?.pick(lang) ?? daily?.motivation?.body.pick(lang) ?? '',
    'updated': clock.now().millisecondsSinceEpoch,
  };
}

/// Keeps the home-screen widgets in step with today's upasona and the daily mantra.
/// Watched by the Today screen, so it runs while the app is in use.
final homeWidgetSyncProvider = Provider<void>((ref) {
  final today = ref.watch(upasonaTodayProvider).value;
  final daily = ref.watch(dailyEntryProvider(localDate())).value;
  final lang = ref.watch(settingsProvider.select((s) => s.languageCode));
  final next = today == null ? null : ref.watch(upasonaNextDayProvider(today.date)).value;
  if (today == null && daily == null) return;
  final l = lookupAppLocalizations(Locale(lang));
  ref.read(homeWidgetProvider).publish(homeWidgetData(l: l, lang: lang, today: today, next: next, daily: daily), refreshAt: widgetRefreshTimes(today, next));
});

/// When the widget's phase changes: each slot's start and window end, and the next day's start.
List<DateTime> widgetRefreshTimes(UpasonaToday? today, ({Slot slot, DateTime at})? next) {
  final out = <DateTime>[
    for (final s in today?.slots ?? const <TodaySlot>[])
      if (s.schedule case final e?) ...[e.startsAt, e.startsAt.add(Duration(minutes: e.windowMinutes))],
    ?next?.at,
  ]..sort();
  return out;
}
