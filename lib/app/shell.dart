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

  /// Branch order in the router: Today, Practice, Chat, Learn, More.
  static const chatBranch = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chatOn = ref.watch(featureOnProvider)('chatbot');
    final items = [
      (0, Icons.wb_sunny_outlined, Icons.wb_sunny, l10n.navToday),
      (1, Icons.self_improvement_outlined, Icons.self_improvement, l10n.navPractice),
      if (chatOn) (chatBranch, Icons.forum_outlined, Icons.forum, l10n.navChat),
      (3, Icons.menu_book_outlined, Icons.menu_book, l10n.navLearn),
      (4, Icons.more_horiz, Icons.more_horiz, l10n.navMore),
    ];
    final selected = items.indexWhere((i) => i.$1 == shell.currentIndex).clamp(0, items.length - 1);
    void go(int i) {
      final branch = items[i].$1;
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
            leading: const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: OmMark(size: 36)),
            destinations: [for (final (_, o, s, l) in items) NavigationRailDestination(icon: Icon(o), selectedIcon: Icon(s), label: Text(l))],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: Column(children: [Expanded(child: shell), const MiniPlayer()])),
      ]),
    );
  }
}

/// App bar actions on every tab: inbox (with unread badge) and profile.
class ShellActions extends ConsumerWidget {
  const ShellActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final unread = signedIn ? ref.watch(inboxProvider).value?.unread ?? 0 : 0;
    return Row(mainAxisSize: .min, children: [
      IconButton(
        tooltip: unread > 0 ? '${l10n.inbox} ($unread ${l10n.unread})' : l10n.inbox,
        onPressed: () => context.push('/inbox'),
        icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_none)),
      ),
      IconButton(tooltip: l10n.profile, onPressed: () => context.push('/profile'), icon: const Icon(Icons.account_circle_outlined)),
    ]);
  }
}
