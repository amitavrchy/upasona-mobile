import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../../data/providers.dart';
import '../auth/auth_controller.dart';

class InboxItem {
  const InboxItem({required this.id, required this.category, required this.title, required this.body, required this.createdAt, this.openedAt});
  final String id;
  final String category;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? openedAt;

  factory InboxItem.fromJson(Map<String, dynamic> j) => InboxItem(
        id: j['id'] as String,
        category: j['category'] as String? ?? '',
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        createdAt: DateTime.parse(j['createdAt'] as String),
        openedAt: j['openedAt'] == null ? null : DateTime.tryParse(j['openedAt'] as String),
      );

  InboxItem opened(DateTime at) => InboxItem(id: id, category: category, title: title, body: body, createdAt: createdAt, openedAt: at);
}

class InboxState {
  const InboxState(this.items, {this.hasMore = false, this.loadingMore = false});
  final List<InboxItem> items;
  final bool hasMore;
  final bool loadingMore;
  int get unread => items.where((i) => i.openedAt == null).length;
}

/// `GET /notifications/inbox` (50 per page, `before` cursor). Empty when signed out.
class InboxNotifier extends AsyncNotifier<InboxState> {
  static const _page = 50;

  @override
  Future<InboxState> build() async {
    if (ref.watch(authProvider) is! SignedIn) return const InboxState([]);
    final items = await _fetch(null);
    return InboxState(items, hasMore: items.length == _page);
  }

  Future<List<InboxItem>> _fetch(DateTime? before) async {
    final list = await ref.read(apiClientProvider).get<List<dynamic>>('/notifications/inbox', query: {'before': before?.toUtc().toIso8601String()});
    return [for (final j in list) InboxItem.fromJson((j as Map).cast<String, dynamic>())];
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.loadingMore || s.items.isEmpty) return;
    state = AsyncData(InboxState(s.items, hasMore: true, loadingMore: true));
    try {
      final more = await _fetch(s.items.last.createdAt);
      state = AsyncData(InboxState([...s.items, ...more], hasMore: more.length == _page));
    } catch (_) {
      state = AsyncData(InboxState(s.items, hasMore: true));
    }
  }

  Future<void> markOpened(String id) async {
    final s = state.value;
    if (s == null) return;
    final now = DateTime.now();
    state = AsyncData(InboxState([for (final i in s.items) i.id == id && i.openedAt == null ? i.opened(now) : i], hasMore: s.hasMore));
    try {
      await ref.read(apiClientProvider).post<Object?>('/notifications/$id/opened');
    } catch (_) {
      // Best effort; the badge already cleared locally.
    }
  }
}

final inboxProvider = AsyncNotifierProvider<InboxNotifier, InboxState>(InboxNotifier.new);

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final inbox = ref.watch(inboxProvider);
    final lang = ref.watch(settingsProvider).languageCode;
    final fmt = DateFormat.yMMMd(lang).add_jm();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.inbox)),
      body: !signedIn
          ? _Centered(icon: Icons.lock_outline, text: l10n.signInPrompt, action: FilledButton(onPressed: () => context.push('/sign-in?next=/inbox'), child: Text(l10n.signInTitle)))
          : switch (inbox) {
              AsyncData(:final value) when value.items.isEmpty => _Centered(icon: Icons.inbox_outlined, text: l10n.inboxEmpty),
              AsyncData(:final value) => RefreshIndicator(
                  onRefresh: () => ref.refresh(inboxProvider.future),
                  child: ListView.separated(
                    itemCount: value.items.length + (value.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      if (i == value.items.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: value.loadingMore
                                ? const CircularProgressIndicator()
                                : OutlinedButton(onPressed: () => ref.read(inboxProvider.notifier).loadMore(), child: Text(l10n.loadMore)),
                          ),
                        );
                      }
                      final n = value.items[i];
                      final unread = n.openedAt == null;
                      return ContentWidth(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(unread ? Icons.circle : Icons.circle_outlined, size: 12, color: unread ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline, semanticLabel: unread ? l10n.unread : null),
                          title: Text(n.title, style: unread ? const TextStyle(fontWeight: FontWeight.w600) : null),
                          subtitle: Text('${n.body}\n${fmt.format(n.createdAt.toLocal())}'),
                          isThreeLine: true,
                          onTap: () => ref.read(inboxProvider.notifier).markOpened(n.id),
                        ),
                      );
                    },
                  ),
                ),
              AsyncError(:final error) => _Centered(
                  icon: Icons.cloud_off,
                  text: errorMessage(context, error),
                  action: TextButton(onPressed: () => ref.invalidate(inboxProvider), child: Text(l10n.retry)),
                ),
              _ => Center(child: CircularProgressIndicator(semanticsLabel: l10n.loading)),
            },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: .min, children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}
