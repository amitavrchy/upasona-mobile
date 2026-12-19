import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vedic.dart';
import '../../data/api_exception.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../community/donations.dart' show formatMoney;
import '../community/membership.dart';

/// Premium features the server can lock (`premium.features`); the same keys as the app's
/// feature names (featureOfLocation).
const premiumFeatureKeys = {'panjika', 'temples', 'chatbot', 'sanskrit', 'audio', 'videos', 'library', 'scripture', 'quiz', 'names', 'kids', 'pandits'};

class PremiumBenefit {
  const PremiumBenefit({required this.icon, required this.title, this.body});
  final String icon;
  final LocalizedText title;
  final LocalizedText? body;
  factory PremiumBenefit.fromJson(Map j) => PremiumBenefit(icon: j['icon'] as String? ?? 'star', title: LocalizedText.fromJson(j['title']), body: LocalizedText.maybe(j['body']));
}

/// `GET /me/premium` (signed in) or the public settings (signed out).
class PremiumState {
  const PremiumState({
    required this.signedIn,
    this.active = false,
    this.reason = 'not_member',
    this.until,
    this.daysLeft,
    this.features = const {},
    this.packages = const [1, 3, 6, 12],
    this.benefits = const [],
    this.graceDays = 15,
    this.tierName,
  });
  final bool signedIn, active;
  final String reason;
  final String? until;
  final int? daysLeft;
  final Set<String> features;
  final List<int> packages;
  final List<PremiumBenefit> benefits;
  final int graceDays;
  final LocalizedText? tierName;

  /// Whether [feature] is locked for this person right now.
  bool locks(String? feature) => feature != null && features.contains(feature) && !active;

  static List<PremiumBenefit> _benefits(Object? v) => [for (final b in v as List? ?? const []) PremiumBenefit.fromJson(b as Map)];
  static List<int> _packages(Object? v) => [for (final n in v as List? ?? const [1, 3, 6, 12]) (n as num).toInt()];

  factory PremiumState.fromJson(Map j) => PremiumState(
        signedIn: true,
        active: j['active'] == true,
        reason: j['reason'] as String? ?? 'not_member',
        until: j['until'] as String?,
        daysLeft: (j['daysLeft'] as num?)?.toInt(),
        features: {for (final f in j['features'] as List? ?? const []) '$f'},
        packages: _packages(j['packages']),
        benefits: _benefits(j['benefits']),
        graceDays: (j['graceDays'] as num?)?.toInt() ?? 15,
        tierName: LocalizedText.maybe((j['tier'] as Map?)?['name']),
      );

  factory PremiumState.signedOut(Map settings) => PremiumState(
        signedIn: false,
        reason: 'signed_out',
        features: {for (final f in settings['premium.features'] as List? ?? const []) '$f'},
        packages: _packages(settings['premium.packages']),
        benefits: _benefits(settings['premium.benefits']),
        graceDays: (settings['premium.graceDays'] as num?)?.toInt() ?? 15,
      );
}

final premiumProvider = FutureProvider<PremiumState>((ref) async {
  final api = ref.watch(apiClientProvider);
  if (ref.watch(authProvider) is SignedIn) return PremiumState.fromJson(await api.get<Map<String, dynamic>>('/me/premium'));
  return PremiumState.signedOut(await api.get<Map<String, dynamic>>('/settings'));
});

/// Whether an error is the server's "this needs premium" answer.
bool isPremiumRequired(Object? e) => e is ApiException && e.statusCode == 403 && e.errorCode == 'premium_required';

IconData benefitIcon(String name) => switch (name) {
      'calendar_month' => Icons.calendar_month,
      'temple_hindu' => Icons.temple_hindu,
      'forum' => Icons.forum_outlined,
      'translate' => Icons.translate,
      'music_note' => Icons.music_note,
      'smart_display' => Icons.smart_display_outlined,
      'menu_book' => Icons.menu_book,
      'local_library' => Icons.local_library_outlined,
      'quiz' => Icons.quiz_outlined,
      'child_care' => Icons.child_care,
      'person' => Icons.person_outline,
      _ => Icons.workspace_premium_outlined,
    };

String premiumReasonText(AppLocalizations l, PremiumState s) => switch (s.reason) {
      'staff' => l.premiumStaff,
      'free_membership' => l.premiumFree,
      'dues_overdue' => l.premiumReasonOverdue,
      'membership_inactive' => l.premiumReasonInactive,
      'signed_out' => l.premiumLockedSignIn,
      _ => l.premiumReasonNotMember,
    };

/// A small gold "premium" mark for tiles and headers.
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 8, vertical: 2),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Vedic.goldLight, Vedic.gold]), borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.workspace_premium, size: compact ? 11 : 13, color: Vedic.kumkum),
          if (!compact) ...[
            const SizedBox(width: 3),
            Text(context.l10n.premiumBadge, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Vedic.kumkum, fontWeight: FontWeight.w800)),
          ],
        ]),
      );
}

/// The dawn-gradient banner at the top of the premium screen.
class _Hero extends StatelessWidget {
  const _Hero({required this.state});
  final PremiumState? state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    const ink = Color(0xFFFFF3DC);
    final s = state;
    final lang = Localizations.localeOf(context).languageCode;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Vedic.dawn, stops: [0, 0.6, 1])),
        child: Stack(children: [
          const Positioned(right: -60, top: -60, width: 220, height: 220, child: Opacity(opacity: 0.22, child: CustomPaint(painter: MandalaPainter(Vedic.goldLight)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Vedic.goldLight.withValues(alpha: 0.2), border: Border.all(color: Vedic.goldLight.withValues(alpha: 0.6))),
                  child: const Icon(Icons.workspace_premium, color: Vedic.goldLight, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.premiumTitle, style: t.headlineSmall?.copyWith(color: ink)),
                    Text(l.premiumHeadline, style: t.bodyMedium?.copyWith(color: Vedic.goldLight)),
                  ]),
                ),
              ]),
              if (s != null) ...[
                const SizedBox(height: 16),
                Container(height: 1, color: Vedic.goldLight.withValues(alpha: 0.4)),
                const SizedBox(height: 14),
                Row(children: [
                  Icon(s.active ? Icons.verified : Icons.lock_outline, color: s.active ? Vedic.goldLight : ink, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.active ? l.premiumActive : l.premiumOff, style: t.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w700))),
                ]),
                const SizedBox(height: 4),
                Text(
                  s.active && s.until != null ? l.premiumActiveUntil(DateFormat.yMMMMd(lang).format(DateTime.parse(s.until!))) : premiumReasonText(l, s),
                  style: t.bodyMedium?.copyWith(color: ink.withValues(alpha: 0.9), height: 1.4),
                ),
                if (s.tierName != null) ...[
                  const SizedBox(height: 8),
                  Text(s.tierName!.pick(lang), style: t.labelLarge?.copyWith(color: Vedic.goldLight)),
                ],
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

/// `/premium`: the benefits, the person's status, and month packages paid as dues
/// (bKash/Nagad/Rocket/bank + transaction ID, verified by an admin).
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key, this.locked});

  /// The feature that sent the person here, if any.
  final String? locked;
  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  int? _package;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final res = ref.watch(premiumProvider);
    final s = res.value;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final mine = signedIn ? ref.watch(myMembershipProvider).value : null;
    final m = mine?.membership;
    final fee = m?.monthlyFee ?? 0;
    final currency = m?.currency ?? 'BDT';
    final packages = s?.packages ?? const [1, 3, 6, 12];
    final pick = _package ?? (packages.length > 1 ? packages[1] : packages.firstOrNull) ?? 1;
    return Scaffold(
      appBar: AppBar(title: Text(l.premiumTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myMembershipProvider);
          ref.invalidate(premiumProvider);
          await ref.read(premiumProvider.future).catchError((_) => const PremiumState(signedIn: false));
        },
        child: ListView(padding: const EdgeInsets.only(top: 12, bottom: 32), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (widget.locked != null && s != null && !s.active)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: cs.secondaryContainer,
                  child: ListTile(
                    leading: Icon(Icons.lock_outline, color: cs.onSecondaryContainer),
                    title: Text(l.premiumLockedTitle, style: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.w700)),
                    subtitle: Text(signedIn ? l.premiumLockedBody : l.premiumLockedSignIn, style: TextStyle(color: cs.onSecondaryContainer)),
                  ),
                ),
              _Hero(state: s),
              if (s != null && s.active && s.daysLeft != null && s.daysLeft! <= 5 && s.reason == 'member')
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    margin: EdgeInsets.zero,
                    color: Vedic.haldi.withValues(alpha: 0.18),
                    child: ListTile(leading: const Icon(Icons.hourglass_bottom, color: Vedic.kesari), title: Text(l.premiumDaysLeft(s.daysLeft!))),
                  ),
                ),
              if (res.hasError && s == null) Padding(padding: const EdgeInsets.all(16), child: Text(l.errorGeneric, textAlign: TextAlign.center)),
              SectionHeader(l.premiumBenefits),
              if (s == null && res.isLoading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
              if (s != null)
                GridView.count(
                  crossAxisCount: context.windowSize == WindowSize.compact ? 2 : 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: [
                    for (final b in s.benefits)
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Vedic.goldLight.withValues(alpha: 0.6), Vedic.saffron.withValues(alpha: 0.25)])),
                              child: Icon(benefitIcon(b.icon), color: Vedic.kumkum, size: 21),
                            ),
                            const SizedBox(height: 10),
                            Text(b.title.pick(lang), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                            if (b.body != null) ...[
                              const SizedBox(height: 4),
                              Expanded(child: Text(b.body!.pick(lang), style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant), overflow: TextOverflow.fade)),
                            ],
                          ]),
                        ),
                      ),
                  ],
                ),
              if (s != null && s.reason != 'staff' && s.reason != 'free_membership') ...[
                SectionHeader(l.premiumPackages),
                if (!signedIn)
                  FilledButton.icon(onPressed: () => context.push('/sign-in?next=/premium'), icon: const Icon(Icons.login), label: Text(l.signInTitle))
                else if (m == null || !m.canPay)
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(premiumReasonText(l, s), style: t.bodyMedium),
                    const SizedBox(height: 12),
                    FilledButton.icon(onPressed: () => context.push('/membership'), icon: const Icon(Icons.card_membership), label: Text(l.premiumBecomeMember)),
                  ])
                else ...[
                  Row(children: [
                    for (final n in packages)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _PackageTile(months: n, selected: n == pick, price: fee > 0 ? formatMoney(fee * n, currency, lang) : null, onTap: () => setState(() => _package = n)),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('premium-pay'),
                    onPressed: () => context.push('/membership/pay?months=$pick'),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(s.active ? l.premiumPayMore : l.premiumPay),
                  ),
                ],
                const SizedBox(height: 14),
                _Note(icon: Icons.info_outline, text: l.premiumHowTo),
                const SizedBox(height: 6),
                _Note(icon: Icons.schedule, text: l.premiumGrace(s.graceDays)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({required this.months, required this.selected, required this.onTap, this.price});
  final int months;
  final bool selected;
  final String? price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Material(
      color: selected ? cs.primary : cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: selected ? cs.primary : cs.outlineVariant, width: selected ? 2 : 1)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(children: [
            Text('$months', style: t.headlineSmall?.copyWith(color: selected ? cs.onPrimary : cs.primary, fontWeight: FontWeight.w800)),
            Text(context.l10n.premiumMonths(months).replaceFirst('$months', '').trim(), style: t.labelMedium?.copyWith(color: selected ? cs.onPrimary : cs.onSurfaceVariant)),
            if (price != null) ...[
              const SizedBox(height: 4),
              FittedBox(child: Text(price!, style: t.labelSmall?.copyWith(color: selected ? cs.onPrimary : cs.onSurface, fontWeight: FontWeight.w700))),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: cs.onSurfaceVariant),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4))),
    ]);
  }
}

/// A compact card for the home screen and More: premium status with a link.
class PremiumStatusCard extends ConsumerWidget {
  const PremiumStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(premiumProvider).value;
    if (s == null || s.features.isEmpty || s.reason == 'staff') return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final soon = s.active && s.daysLeft != null && s.daysLeft! <= 5 && s.reason == 'member';
    if (s.active && !soon) return const SizedBox.shrink();
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/premium'),
        child: Ink(
          decoration: BoxDecoration(gradient: LinearGradient(colors: [Vedic.goldLight.withValues(alpha: 0.55), Vedic.saffron.withValues(alpha: 0.18)])),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(children: [
            const Icon(Icons.workspace_premium, color: Vedic.kumkum, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(soon ? l.premiumDaysLeft(s.daysLeft!) : l.premiumOff, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Vedic.kumkum)),
                if (!soon) Text(premiumReasonText(l, s), style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
            const Icon(Icons.chevron_right, color: Vedic.kumkum),
          ]),
        ),
      ),
    );
  }
}
