import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/player_widgets.dart';
import '../core/tenant/tenant.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/vedic.dart';
import '../features/auth/auth_controller.dart';
import '../features/inbox/inbox.dart';
import '../features/premium/premium.dart';
import 'app.dart';
import 'router.dart';

/// Bottom navigation on phones, a navigation rail on tablets.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  static const _mantras = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // In the order of the router's branches; a tab of a feature the organisation turned off is left out.
    final on = ref.watch(featureOnProvider);
    final items = [
      (0, Icons.wb_sunny_outlined, Icons.wb_sunny, l10n.navToday),
      (1, Icons.self_improvement_outlined, Icons.self_improvement, l10n.navPractice),
      if (on(featureOfLocation(Routes.nityakarma))) (_mantras, Icons.auto_stories_outlined, Icons.auto_stories, l10n.navNityakarma),
      (3, Icons.menu_book_outlined, Icons.menu_book, l10n.navLearn),
      (4, Icons.groups_outlined, Icons.groups, l10n.navSangathan),
      (5, Icons.more_horiz, Icons.more_horiz, l10n.navMore),
    ];
    final at = items.indexWhere((i) => i.$1 == shell.currentIndex);
    final selected = at < 0 ? 0 : at;
    final locked = ref.watch(premiumProvider.select((p) => p.value?.locks(featureOfLocation(Routes.nityakarma)) ?? false));
    void go(int i) {
      final branch = items[i].$1;
      // Premium-only: open the premium page over this tab, so that going back returns here.
      if (branch == _mantras && locked) {
        context.push(Routes.nityakarma);
        return;
      }
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
    }

    if (context.windowSize == WindowSize.compact) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: Column(mainAxisSize: .min, children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: go,
            labelTextStyle: _fittedLabels(context, [for (final i in items) i.$4]),
            destinations: [for (final (_, o, s, l) in items) NavigationDestination(icon: Icon(o), selectedIcon: Icon(s), label: l)],
          ),
        ]),
      );
    }
    return Scaffold(
      body: Row(children: [
        SafeArea(
          child: NavigationRail(
            selectedIndex: selected,
            onDestinationSelected: go,
            labelType: NavigationRailLabelType.all,
            leading: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: ref.watch(tenantProvider) == null ? const BrandLogo(size: 36) : const OmMark(size: 36)),
            destinations: [for (final (_, o, s, l) in items) NavigationRailDestination(icon: Icon(o), selectedIcon: Icon(s), label: Text(l))],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: Column(children: [Expanded(child: shell), const MiniPlayer()])),
      ]),
    );
  }
}

/// The tab labels, made smaller where needed to keep the longest one on one line.
WidgetStateProperty<TextStyle?>? _fittedLabels(BuildContext context, List<String> labels) {
  final theme = Theme.of(context);
  final style = theme.navigationBarTheme.labelTextStyle;
  if (style == null) return null;
  // The selected label is the widest (bold); what its style leaves out comes from the page's text.
  final selected = DefaultTextStyle.of(context).style.merge(theme.textTheme.bodyMedium).merge(style.resolve({WidgetState.selected}));
  final size = selected.fontSize ?? 14;
  final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3); // as the bar itself does
  var widest = 0.0;
  for (final l in labels) {
    final p = TextPainter(text: TextSpan(text: l, style: selected), textDirection: Directionality.of(context), textScaler: scaler)..layout();
    widest = max(widest, p.width);
    p.dispose();
  }
  final room = MediaQuery.sizeOf(context).width / labels.length - 4;
  if (widest <= room) return null;
  final fitted = max(8.0, size * room / widest);
  return WidgetStateProperty.resolveWith((s) => style.resolve(s)?.copyWith(fontSize: fitted));
}

/// App bar actions on every tab: ask (when the assistant is on), inbox (with unread badge) and profile.
class ShellActions extends ConsumerWidget {
  const ShellActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final unread = signedIn ? ref.watch(inboxProvider).value?.unread ?? 0 : 0;
    return Row(mainAxisSize: .min, children: [
      if (ref.watch(featureOnProvider)('chatbot'))
        IconButton(tooltip: l10n.navChat, onPressed: () => context.push('/chat'), icon: const Icon(Icons.question_answer_outlined)),
      IconButton(
        tooltip: unread > 0 ? '${l10n.inbox} ($unread ${l10n.unread})' : l10n.inbox,
        onPressed: () => context.push('/inbox'),
        icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none)),
      ),
      IconButton(tooltip: l10n.profile, onPressed: () => context.push('/profile'), icon: const Icon(Icons.account_circle_outlined)),
    ]);
  }
}
