import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/player_widgets.dart';
import '../core/tenant/tenant.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/vedic.dart';
import '../features/auth/auth_controller.dart';
import '../features/inbox/inbox.dart';
import 'app.dart';

/// Bottom navigation on phones, a navigation rail on tablets.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // In the order of the router's branches.
    final items = [
      (Icons.wb_sunny_outlined, Icons.wb_sunny, l10n.navToday),
      (Icons.self_improvement_outlined, Icons.self_improvement, l10n.navPractice),
      (Icons.menu_book_outlined, Icons.menu_book, l10n.navLearn),
      (Icons.groups_outlined, Icons.groups, l10n.navSangathan),
      (Icons.more_horiz, Icons.more_horiz, l10n.navMore),
    ];
    final selected = shell.currentIndex;
    void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

    if (context.windowSize == WindowSize.compact) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: Column(mainAxisSize: .min, children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: go,
            // The smallest phones: keep the longest label on one line.
            labelTextStyle: MediaQuery.sizeOf(context).width < 360
                ? WidgetStateProperty.resolveWith((s) => Theme.of(context).navigationBarTheme.labelTextStyle?.resolve(s)?.copyWith(fontSize: 10.5))
                : null,
            destinations: [for (final (o, s, l) in items) NavigationDestination(icon: Icon(o), selectedIcon: Icon(s), label: l)],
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
            leading: const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: OmMark(size: 36)),
            destinations: [for (final (o, s, l) in items) NavigationRailDestination(icon: Icon(o), selectedIcon: Icon(s), label: Text(l))],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: Column(children: [Expanded(child: shell), const MiniPlayer()])),
      ]),
    );
  }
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
