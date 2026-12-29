import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/config/providers.dart';
import '../../core/home_widget/home_widget_sync.dart';
import '../../core/settings/settings.dart';
import '../../core/site/site_settings.dart';
import '../../core/tenant/tenant.dart';
import '../../core/tenant/tenant_screens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/vedic.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../community/events.dart' show eventKindLabel;
import '../community/onusthan.dart';
import '../conduct/conduct.dart';
import '../daily/daily.dart';
import '../hub/feature_catalog.dart';
import '../hub/hub_screen.dart';
import '../premium/premium.dart';
import '../sangathan/sangathan_widgets.dart';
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

/// Today, laid out like a front page: the next upasona with its countdown, what the organisation
/// stands for, the greeting, the conduct tracker's outcome, invitations and premium status, two
/// highlights, the daily Vedavani, then the practice calendar, today's sessions, the rest of the day's practice and the next events.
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
        title: Row(children: [if (tenant == null) const BrandLogo(size: 28) else const OmMark(size: 26), const SizedBox(width: 10), Flexible(child: Text(appTitle(context, ref), overflow: TextOverflow.ellipsis))]),
        actions: const [ShellActions()],
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        ContentWidth(
          maxWidth: 960,
          child: Column(crossAxisAlignment: .stretch, children: [
            const SizedBox(height: 8),
            // The next upasona and the time left come before everything else.
            if (on('upasona')) ...[const UpasonaStatusCard(), const SizedBox(height: 8)],
            if (tenant != null) ...[TenantHeader(tenant: tenant), const SizedBox(height: 12)],
            const PrinciplesBanner(),
            _Greeting(name: name),
            if (!config.isProd) Padding(padding: const EdgeInsets.only(top: 4), child: Text(config.apiBaseUrl, style: t.bodySmall)),
            // The daily conduct tracker's outcome follows the greeting, then invitations
            // (countdown or a pay button) and premium status, then the day's practice.
            const SizedBox(height: 12),
            const ConductHomeCard(),
            const SizedBox(height: 4),
            const InvitesHomeSection(),
            const _PremiumSlot(),
            const _Highlights(),
            if (on('daily')) const _Vedavani(),
            if (on('upasona')) ...[
              SectionHeader(l.recordTitle),
              const UpasonaRecordCard(),
              SectionHeader(l.todaySessions),
              const TodaySlots(),
            ],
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
            const UpcomingEventsSection(),
            const PoweredByLine(),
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

/// Two half-width highlights under the hero: scripture and the next event.
class _Highlights extends ConsumerWidget {
  const _Highlights();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final next = ref.watch(upcomingEventsProvider).firstOrNull;
    final tiles = [
      if (ref.watch(featureOnProvider)('scripture'))
        _HighlightTile(tag: l.featScripture, title: l.homeReadScripture, route: '/scripture', colors: const [Vedic.kesari, Color(0xFF5E120E)]),
      if (next != null)
        _HighlightTile(
          tag: eventKindLabel(l, next.kind),
          title: next.title.pick(lang),
          detail: DateFormat.MMMd(lang).format(next.startsAt.toLocal()),
          route: '/events/${next.id}',
          colors: const [Vedic.kumkum, Vedic.night],
        ),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: .stretch, spacing: 10, children: [for (final t in tiles) Expanded(child: t)]),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({required this.tag, required this.title, required this.route, required this.colors, this.detail});
  final String tag, title, route;
  final String? detail;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const ink = Color(0xFFFFF3DC);
    return Material(
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(route),
        child: Ink(
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
          child: Stack(children: [
            const Positioned(right: -40, top: -40, width: 130, height: 130, child: Opacity(opacity: 0.2, child: CustomPaint(painter: MandalaPainter(Vedic.goldLight)))),
            Container(
              constraints: const BoxConstraints(minHeight: 128),
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(12),
              child: Column(mainAxisSize: .min, crossAxisAlignment: .start, children: [
                KindTag(tag, onDark: true),
                const SizedBox(height: 6),
                Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: t.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w700)),
                if (detail != null) Text(detail!, style: t.bodySmall?.copyWith(color: ink)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The mantra of the day under a centred heading; nothing on a day without one.
class _Vedavani extends ConsumerWidget {
  const _Vedavani();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dailyEntryProvider(localDate())).value;
    if (d == null || d.isEmpty) return const DailyMantraCard();
    final t = Theme.of(context);
    return Column(crossAxisAlignment: .stretch, children: [
      Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Semantics(header: true, child: Text(context.l10n.homeVedavani, textAlign: TextAlign.center, style: t.textTheme.titleLarge?.copyWith(color: t.colorScheme.primary))),
      ),
      const DailyMantraCard(),
    ]);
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
    final now = clock.now();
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
