import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/config/providers.dart';
import '../../core/home_widget/home_widget_sync.dart';
import '../../core/settings/settings.dart';
import '../../core/tenant/tenant.dart';
import '../../core/tenant/tenant_screens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vedic.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../community/onusthan.dart';
import '../conduct/conduct.dart';
import '../daily/daily.dart';
import '../hub/feature_catalog.dart';
import '../hub/hub_screen.dart';
import '../premium/premium.dart';
import '../upasona/upasona_status.dart';
import '../upasona/upasona_widgets.dart';
import 'practice_record.dart';

/// Greeting by the hour: dawn, day, dusk or night.
String greetingFor(AppLocalizations l, DateTime now) => switch (now.hour) {
      >= 4 && < 12 => l.greetMorning,
      >= 12 && < 16 => l.greetDay,
      >= 16 && < 20 => l.greetEvening,
      _ => l.greetNight,
    };

/// A line from the scriptures, a different one each day.
String blessingOfDay(AppLocalizations l, DateTime now) {
  final lines = l.dailyBlessings.split('|');
  final day = now.difference(DateTime(now.year)).inDays;
  return lines[day % lines.length].trim();
}

/// Today: the greeting, the conduct tracker's outcome, invitations and premium status, then
/// upasona, the practice calendar and the rest of the day's practice.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final auth = ref.watch(authProvider);
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final name = auth is SignedIn ? auth.me.name : null;
    final cols = context.windowSize == WindowSize.compact ? 2 : 4;
    final on = ref.watch(featureOnProvider);
    final tenant = ref.watch(tenantProvider);
    final practice = [for (final e in FeatureCatalog.practice) if (on(e.feature)) e];
    ref.watch(homeWidgetSyncProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [const OmMark(size: 26), const SizedBox(width: 10), Flexible(child: Text(appTitle(context, ref), overflow: TextOverflow.ellipsis))]),
        actions: const [ShellActions()],
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        ContentWidth(
          maxWidth: 960,
          child: Column(crossAxisAlignment: .stretch, children: [
            const SizedBox(height: 8),
            if (tenant != null) ...[TenantHeader(tenant: tenant), const SizedBox(height: 12)],
            _Greeting(name: name),
            if (!config.isProd) Padding(padding: const EdgeInsets.only(top: 4), child: Text(config.apiBaseUrl, style: t.bodySmall)),
            // The daily conduct tracker's outcome sits at the very top, then invitations
            // (countdown or a pay button) and premium status, then the day's practice.
            const SizedBox(height: 12),
            const ConductHomeCard(),
            const SizedBox(height: 4),
            const InvitesHomeSection(),
            const _PremiumSlot(),
            if (on('upasona')) ...[
              const SizedBox(height: 12),
              const UpasonaStatusCard(),
              SectionHeader(l.recordTitle),
              const UpasonaRecordCard(),
              SectionHeader(l.todaySessions),
              const TodaySlots(),
            ],
            if (on('daily')) ...[SectionHeader(l.featMantra), const DailyMantraCard()],
            if (practice.isNotEmpty) ...[
              SectionHeader(l.navPractice),
              GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [for (final e in practice) FeatureTile(entry: e)],
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Premium status (expired, or ending within days), with its own spacing; nothing when all is well.
class _PremiumSlot extends ConsumerWidget {
  const _PremiumSlot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(premiumProvider).value;
    final show = s != null && s.features.isNotEmpty && s.reason != 'staff' && (!s.active || (s.reason == 'member' && (s.daysLeft ?? 99) <= 5));
    if (!show) return const SizedBox.shrink();
    return const Padding(padding: EdgeInsets.only(top: 12), child: PremiumStatusCard());
  }
}

/// The dawn-coloured greeting with today's date and a line from the scriptures.
class _Greeting extends ConsumerWidget {
  const _Greeting({this.name});
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final now = DateTime.now();
    final greet = greetingFor(l, now);
    final hasName = name != null && name!.trim().isNotEmpty;
    const ink = Color(0xFFFFF3DC);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Vedic.dawn, stops: [0, 0.6, 1])),
        child: Stack(children: [
          const Positioned(right: -50, top: -50, width: 210, height: 210, child: Opacity(opacity: 0.22, child: CustomPaint(painter: MandalaPainter(Vedic.goldLight)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(DateFormat.yMMMMEEEEd(lang).format(now), style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Vedic.goldLight)),
              const SizedBox(height: 6),
              Text(hasName ? '$greet, ${name!.trim()}' : greet, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: ink)),
              const SizedBox(height: 10),
              Container(height: 1, width: 120, color: Vedic.goldLight.withValues(alpha: 0.6)),
              const SizedBox(height: 10),
              Text(blessingOfDay(l, now), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ink, height: 1.45, fontStyle: FontStyle.italic)),
            ]),
          ),
        ]),
      ),
    );
  }
}
