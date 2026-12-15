import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/vedic.dart';
import '../../core/widgets/error_text.dart';
import '../../data/api_exception.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'chat_data.dart';

String tradLabel(AppLocalizations l, String t) => switch (t) {
      'vaishnava' => l.tradVaishnava,
      'shaiva' => l.tradShaiva,
      'shakta' => l.tradShakta,
      'smarta' => l.tradSmarta,
      'advaita' => l.tradAdvaita,
      'dvaita' => l.tradDvaita,
      'vishishtadvaita' => l.tradVishishtadvaita,
      _ => l.tradGeneral,
    };

String citationLabel(Citation c, String pageWord) => c.page != null ? '${c.title}, $pageWord ${c.page}' : c.title;

void openCitation(BuildContext context, Citation c) {
  final l = context.l10n;
  final target = sourceTarget(c);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.chatCitation(c.n), style: Theme.of(ctx).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(citationLabel(c, l.chatPage), style: Theme.of(ctx).textTheme.titleMedium),
          if (c.citedText.isNotEmpty) ...[const SizedBox(height: 12), Text('“${c.citedText}”', style: Theme.of(ctx).textTheme.bodyLarge)],
          if (target != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(l.chatSources),
                onPressed: () {
                  Navigator.pop(ctx);
                  target.startsWith('/') ? context.push(target) : launchUrl(Uri.parse(target), mode: LaunchMode.externalApplication);
                },
              ),
            ),
        ]),
      ),
    ),
  );
}

/// Scripture Q&A: streamed answers grounded in approved sources, with citations and feedback.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.inTab = false});

  /// Shown as a tab of the main navigation (inbox and profile in the app bar, no back button).
  final bool inTab;
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _q = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _q.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final q = (text ?? _q.text).trim();
    if (q.length < 2) return;
    _q.clear();
    ref.read(chatProvider.notifier).ask(q);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l.chatTitle), actions: [if (widget.inTab) const ShellActions()]),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const OmMark(size: 72),
              const SizedBox(height: 16),
              Text(l.chatIntro, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => context.push('/sign-in?next=/chat'), child: Text(l.signInTitle)),
            ]),
          ),
        ),
      );
    }
    final s = ref.watch(chatProvider);
    final ctl = ref.read(chatProvider.notifier);
    final t = Theme.of(context).textTheme;
    final err = s.error;
    return Scaffold(
      appBar: AppBar(title: Text(l.chatTitle), actions: [
        IconButton(tooltip: l.chatConversations, icon: const Icon(Icons.history), onPressed: () => context.push('/chat/history')),
        IconButton(tooltip: l.chatNew, icon: const Icon(Icons.add_comment_outlined), onPressed: s.turns.isEmpty ? null : ctl.reset),
        if (widget.inTab) const ShellActions(),
      ]),
      body: Column(children: [
        Expanded(
          child: ListView(controller: _scroll, padding: const EdgeInsets.all(12), children: [
            if (s.turns.isEmpty) ...[
              const SizedBox(height: 16),
              const Center(child: OmMark(size: 64)),
              const SizedBox(height: 16),
              Text(l.chatIntro, style: t.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l.chatScope, style: t.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                for (final q in l.chatSuggestions.split('|'))
                  ActionChip(avatar: const Icon(Icons.auto_awesome, size: 16), label: Text(q.trim()), onPressed: s.streaming ? null : () => _send(q)),
              ]),
            ],
            for (final turn in s.turns) _TurnView(turn: turn),
            if (err != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(err is ApiException && err.statusCode == 429 ? l.chatRateLimited : errorMessage(context, err)),
                ),
              ),
          ]),
        ),
        ExpansionTile(
          dense: true,
          title: Text(s.traditions.isEmpty ? l.chatTraditions : '${l.chatTraditions} (${s.traditions.length})'),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(spacing: 6, children: [
                for (final tr in traditions) FilterChip(label: Text(tradLabel(l, tr)), selected: s.traditions.contains(tr), onSelected: (_) => ctl.toggleTradition(tr)),
              ]),
            ),
          ],
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _q,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 1000,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(hintText: l.chatPlaceholder, border: const OutlineInputBorder(), counterText: ''),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 4),
              s.streaming
                  ? IconButton.filledTonal(tooltip: l.chatStop, icon: const Icon(Icons.stop), onPressed: ctl.stop)
                  : IconButton.filled(tooltip: l.chatSend, icon: const Icon(Icons.send), onPressed: () => _send()),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _TurnView extends ConsumerWidget {
  const _TurnView({required this.turn});
  final Turn turn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final note = switch (turn.status) {
      'not_found' => l.chatNotFoundHelp,
      'stopped' => l.chatStopped,
      _ => null,
    };
    final link = TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: (t.bodySmall?.fontSize ?? 12));
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            margin: const EdgeInsets.only(left: 48, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
            child: Text(turn.question, style: t.bodyLarge?.copyWith(color: cs.onPrimaryContainer)),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(right: 24),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (turn.streaming && turn.text.isEmpty)
                Row(children: [const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 8), Text(l.chatThinking)])
              else if (turn.text.isNotEmpty)
                Semantics(
                  liveRegion: turn.streaming,
                  child: Text.rich(
                    TextSpan(style: t.bodyLarge, children: [
                      for (final seg in segments(turn.text, turn.marks))
                        if (seg is String)
                          TextSpan(text: seg)
                        else
                          TextSpan(
                            text: ' [$seg]',
                            style: link,
                            semanticsLabel: l.chatCitation(seg as int),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                final c = turn.citations.where((c) => c.n == seg).firstOrNull;
                                if (c != null) openCitation(context, c);
                              },
                          ),
                    ]),
                  ),
                ),
              if (turn.failed != null) Text(turn.failed!, style: TextStyle(color: cs.error)),
              if (note != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(note, style: t.bodySmall)),
              if (turn.citations.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(l.chatSources, style: t.labelLarge),
                for (final c in [...turn.citations]..sort((a, b) => a.n.compareTo(b.n)))
                  InkWell(
                    onTap: () => openCitation(context, c),
                    child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text('[${c.n}] ${citationLabel(c, l.chatPage)}', style: t.bodySmall?.copyWith(color: cs.primary))),
                  ),
              ],
              if (!turn.streaming && turn.messageId != null && turn.status == 'answered') _Feedback(turn: turn),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Feedback extends ConsumerStatefulWidget {
  const _Feedback({required this.turn});
  final Turn turn;
  @override
  ConsumerState<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends ConsumerState<_Feedback> {
  bool _flagged = false;

  Future<void> _rate(int rating) async {
    try {
      await ref.read(apiClientProvider).post<dynamic>('/chat/messages/${widget.turn.messageId}/feedback', body: {'rating': rating});
      ref.read(chatProvider.notifier).setFeedback(widget.turn.key, rating);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    }
  }

  Future<void> _flag() async {
    final l = context.l10n;
    final c = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.chatFlag),
        content: TextField(controller: c, autofocus: true, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: l.chatFlagReason)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.chatFlag)),
        ],
      ),
    );
    if (reason == null || reason.length < 2 || !mounted) return;
    try {
      await ref.read(apiClientProvider).post<dynamic>('/chat/messages/${widget.turn.messageId}/flag', body: {'reason': reason});
      setState(() => _flagged = true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = widget.turn.feedback;
    return Row(children: [
      IconButton(tooltip: l.chatHelpful, isSelected: f == 1, icon: const Icon(Icons.thumb_up_outlined), selectedIcon: const Icon(Icons.thumb_up), onPressed: () => _rate(1)),
      IconButton(tooltip: l.chatNotHelpful, isSelected: f == -1, icon: const Icon(Icons.thumb_down_outlined), selectedIcon: const Icon(Icons.thumb_down), onPressed: () => _rate(-1)),
      const Spacer(),
      if (_flagged)
        Flexible(child: Text(l.chatFlagged, style: Theme.of(context).textTheme.bodySmall))
      else
        TextButton.icon(icon: const Icon(Icons.flag_outlined), label: Text(l.chatFlag), onPressed: _flag),
    ]);
  }
}

class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  Future<void> _delete(WidgetRef ref, String id) async {
    await ref.read(apiClientProvider).delete<dynamic>('/chat/conversations/$id').catchError((_) => null);
    if (ref.read(chatProvider).conversationId == id) ref.read(chatProvider.notifier).reset();
    ref.invalidate(conversationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final list = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.chatConversations)),
      body: switch (list) {
        AsyncData(:final value) when value.isEmpty => Center(child: Text(l.chatNoConversations)),
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(conversationsProvider.future),
            child: ListView(children: [
              for (final c in value)
                Dismissible(
                  key: ValueKey(c.id),
                  direction: DismissDirection.endToStart,
                  background: Container(color: Theme.of(context).colorScheme.errorContainer, alignment: Alignment.centerRight, padding: const EdgeInsets.all(16), child: const Icon(Icons.delete)),
                  onDismissed: (_) => _delete(ref, c.id),
                  child: ListTile(
                    title: Text(c.title?.isNotEmpty ?? false ? c.title! : l.chatUntitled, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: DateTime.tryParse(c.updatedAt) == null ? null : Text(DateFormat.yMMMd(lang).add_jm().format(DateTime.parse(c.updatedAt).toLocal())),
                    trailing: IconButton(
                      tooltip: l.delete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(ref, c.id),
                    ),
                    onTap: () async {
                      try {
                        await ref.read(chatProvider.notifier).open(c.id);
                        if (context.mounted) context.pop();
                      } catch (e) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
                      }
                    },
                  ),
                ),
            ]),
          ),
        AsyncError(:final error) => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errorMessage(context, error), textAlign: TextAlign.center),
              TextButton(onPressed: () => ref.invalidate(conversationsProvider), child: Text(l.retry)),
            ]),
          ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
