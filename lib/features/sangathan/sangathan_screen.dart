import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/settings/settings.dart';
import '../../core/site/site_settings.dart';
import '../../core/tenant/tenant.dart';
import '../../core/tenant/tenant_screens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/vedic.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../community/events.dart';
import '../community/membership.dart';
import '../hub/feature_catalog.dart';
import '../hub/hub_screen.dart';
import '../manage/staff_access.dart';
import 'sangathan_widgets.dart';

typedef OfficeBearer = ({String name, LocalizedText role});

/// Office bearers, once the admins publish the list.
final committeeProvider = FutureProvider<List<OfficeBearer>>((ref) async {
  if (!ref.watch(siteProvider.select((s) => s.showCommittee))) return const [];
  final list = await ref.watch(apiClientProvider).get<List<dynamic>>('/membership/committee');
  return [for (final b in list.cast<Map<String, dynamic>>()) (name: b['name'] as String? ?? '', role: LocalizedText.fromJson(b['role']))];
});

/// The Songothon tab: who the organisation is and everything about taking part in and running it.
class SangathanScreen extends ConsumerWidget {
  const SangathanScreen({super.key});

  static const _linkNames = {'facebook': 'Facebook', 'youtube': 'YouTube', 'instagram': 'Instagram', 'telegram': 'Telegram', 'twitter': 'X (Twitter)'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final on = ref.watch(featureOnProvider);
    // The organisation app shows its own organisation, never the one behind the main app.
    final inTenant = ref.watch(tenantCodeProvider) != null;
    final tenant = ref.watch(tenantProvider);
    final org = inTenant ? null : ref.watch(siteProvider).sangathan;
    final name = inTenant ? tenant?.titleIn(lang) : org?.name.pick(lang);
    final tagline = (inTenant ? tenant?.tagline : org?.tagline)?.pick(lang) ?? '';
    final mission = (inTenant ? tenant?.about : org?.mission)?.pick(lang) ?? '';
    final contact = (inTenant ? tenant?.contact : org?.contact) ?? const TenantContact();
    final links = org?.links ?? const <String, Uri>{};
    final canReview = ref.watch(canReviewPaymentsProvider);
    final canMessage = ref.watch(canMessageProvider);
    final committee = ref.watch(committeeProvider).value ?? const [];
    final tiles = [for (final e in FeatureCatalog.sangathan) if (on(e.feature)) e];
    final cols = switch (context.windowSize) { WindowSize.compact => 2, _ => 4 };
    Widget link(IconData icon, String label, String route) =>
        ListTile(leading: Icon(icon), title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: () => context.push(route));

    Future<void> refresh() async {
      ref.invalidate(myMembershipProvider);
      ref.invalidate(eventsProvider(''));
      ref.invalidate(appealsProvider);
      ref.invalidate(committeeProvider);
      await Future.wait([
        ref.read(siteSettingsProvider.notifier).refresh(),
        if (inTenant) ref.read(tenantConfigProvider.notifier).refresh(),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.navSangathan), actions: const [ShellActions()]),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(padding: const EdgeInsets.only(top: 8, bottom: 24), children: [
          ContentWidth(
            maxWidth: 960,
            child: Column(crossAxisAlignment: .stretch, children: [
              _OrgHeader(name: name ?? l.navSangathan, tagline: tagline.isNotEmpty ? tagline : l.sangathanSubtitle, logo: tenant == null ? null : TenantLogo(tenant: tenant, size: 56)),
              if (on('membership')) ...[SectionHeader(l.sangathanMine), const MembershipSummaryCard()],
              if (tiles.isNotEmpty) ...[
                SectionHeader(l.sangathanManage),
                GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [for (final e in tiles) FeatureTile(entry: e)],
                ),
              ],
              if (canReview || canMessage) ...[
                SectionHeader(l.sectionManage),
                if (canReview) link(Icons.fact_check_outlined, l.reviewPayments, '/manage/payments'),
                if (canMessage) ...[
                  link(Icons.sms_outlined, l.messagePeople, '/manage/messages'),
                  link(Icons.history, l.messageLog, '/manage/messages/log'),
                ],
              ],
              const UpcomingEventsSection(limit: 5),
              if (on('donations')) const AppealsSection(),
              if (committee.isNotEmpty) ...[
                SectionHeader(l.sangathanCommittee),
                for (final b in committee) ListTile(leading: const Icon(Icons.person_outline), title: Text(b.name), subtitle: Text(b.role.pick(lang))),
              ],
              if (mission.isNotEmpty) ...[
                SectionHeader(l.homePrinciples),
                Text(mission, style: t.bodyLarge),
                if (org?.missionUrl case final url?)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(icon: const Icon(Icons.open_in_new, size: 18), label: Text(l.sangathanReadFull), onPressed: () => openExternal(context, ref, url)),
                  ),
              ],
              if (!contact.isEmpty || links.isNotEmpty) ...[
                SectionHeader(l.contactUs),
                ContactList(contact: contact),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final e in links.entries) ActionChip(label: Text(_linkNames[e.key] ?? l.sangathanWebsite), onPressed: () => openExternal(context, ref, e.value)),
                ]),
              ],
              const PoweredByLine(),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _OrgHeader extends StatelessWidget {
  const _OrgHeader({required this.name, required this.tagline, this.logo});
  final String name, tagline;
  final Widget? logo;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Column(children: [
          if (logo != null) ...[logo!, const SizedBox(height: 10)],
          Semantics(header: true, child: Text(name, textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(color: cs.onPrimaryContainer))),
          const SizedBox(height: 4),
          Text(tagline, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: cs.onPrimaryContainer)),
        ]),
      ),
    );
  }
}
