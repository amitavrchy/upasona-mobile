import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../data/models/localized.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'common.dart';

const reportReasons = ['spam', 'hate', 'harassment', 'off_topic', 'misinformation', 'other'];

String reasonLabel(AppLocalizations l, String r) => switch (r) {
      'spam' => l.forumReasonSpam,
      'hate' => l.forumReasonHate,
      'harassment' => l.forumReasonHarassment,
      'off_topic' => l.forumReasonOffTopic,
      'misinformation' => l.forumReasonMisinformation,
      _ => l.forumReasonOther,
    };

/// "Ab, ab ,x,,cd" → ["ab", "cd"] (2-30 chars, max 5).
List<String> parseTags(String s) =>
    {for (final x in s.split(',')) x.trim().toLowerCase()}.map((x) => x.length > 30 ? x.substring(0, 30) : x).where((x) => x.length >= 2).take(5).toList();

/// Tapping the same vote again clears it.
int nextVote(int current, int clicked) => current == clicked ? 0 : clicked;

typedef ForumCategory = ({String id, LocalizedText name, bool locked});
typedef PostItem = ({String id, String title, String excerpt, List<String> tags, int answers, int score, bool accepted, bool pinned, String author, DateTime at});

final forumCategoriesProvider = FutureProvider<List<ForumCategory>>((ref) async => [
      for (final c in await ref.watch(apiClientProvider).get<List<dynamic>>('/forum/categories'))
        (id: (c as Map)['id'] as String, name: LocalizedText.fromJson(c['name']), locked: c['locked'] as bool? ?? false),
    ]);

typedef ForumQuery = ({String category, String sort, String q});

final forumPostsProvider = FutureProvider.family<List<PostItem>, ForumQuery>((ref, f) async => [
      for (final p in await ref.watch(apiClientProvider).get<List<dynamic>>('/forum/posts', query: {
        if (f.category.isNotEmpty) 'category': f.category,
        'sort': f.sort,
        if (f.q.trim().length >= 2) 'q': f.q.trim(),
        'limit': 30,
      }))
        (
          id: (p as Map)['id'] as String,
          title: p['title'] as String? ?? '',
          excerpt: p['excerpt'] as String? ?? '',
          tags: [for (final t in p['tags'] as List? ?? const []) t as String],
          answers: (p['answerCount'] as num?)?.toInt() ?? 0,
          score: (p['score'] as num?)?.toInt() ?? 0,
          accepted: p['accepted'] as bool? ?? false,
          pinned: p['pinned'] as bool? ?? false,
          author: ((p['author'] as Map?)?['name'] as String?) ?? '',
          at: DateTime.parse(p['lastActivityAt'] as String? ?? p['createdAt'] as String),
        ),
    ]);

final forumPostProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  ref.watch(authProvider.select((a) => a is SignedIn));
  return ref.watch(apiClientProvider).get<Map<String, dynamic>>('/forum/posts/$id');
});

class ForumScreen extends ConsumerStatefulWidget {
  const ForumScreen({super.key});
  @override
  ConsumerState<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends ConsumerState<ForumScreen> {
  ForumQuery _f = (category: '', sort: 'active', q: '');
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cats = ref.watch(forumCategoriesProvider).value ?? const <ForumCategory>[];
    final res = ref.watch(forumPostsProvider(_f));
    final signedIn = ref.watch(authProvider) is SignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l.forumTitle)),
      floatingActionButton: signedIn
          ? FloatingActionButton.extended(icon: const Icon(Icons.edit), label: Text(l.forumNewPost), onPressed: () => context.push('/forum/new'))
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(forumPostsProvider(_f).future),
        child: ListView(padding: const EdgeInsets.only(bottom: 80), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _q,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: l.forumSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
              onSubmitted: (v) => setState(() => _f = (category: _f.category, sort: _f.sort, q: v)),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), children: [
              for (final (s, label) in [('active', l.forumSortActive), ('new', l.forumSortNew), ('top', l.forumSortTop), ('unanswered', l.forumSortUnanswered)])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ChoiceChip(label: Text(label), selected: _f.sort == s, onSelected: (_) => setState(() => _f = (category: _f.category, sort: s, q: _f.q))),
                ),
            ]),
          ),
          if (cats.isNotEmpty)
            SizedBox(
              height: 52,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: FilterChip(label: Text(l.festivalsAll), selected: _f.category.isEmpty, onSelected: (_) => setState(() => _f = (category: '', sort: _f.sort, q: _f.q)))),
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FilterChip(label: Text(c.name.pick(lang)), selected: _f.category == c.id, onSelected: (_) => setState(() => _f = (category: c.id, sort: _f.sort, q: _f.q))),
                  ),
              ]),
            ),
          switch (res) {
            AsyncData(:final value) when value.isEmpty => emptyView(l.forumEmpty),
            AsyncData(:final value) => Column(children: [
                for (final p in value)
                  ListTile(
                    leading: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('${p.answers}', style: Theme.of(context).textTheme.titleMedium),
                      Icon(p.accepted ? Icons.check_circle : Icons.forum_outlined, size: 16, color: p.accepted ? Colors.green : null),
                    ]),
                    title: Text('${p.pinned ? '📌 ' : ''}${p.title}'),
                    subtitle: Text([p.excerpt, '${p.author} · ${DateFormat.yMMMd(lang).format(p.at.toLocal())}${p.tags.isEmpty ? '' : ' · #${p.tags.join(' #')}'}'].join('\n'),
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                    isThreeLine: true,
                    onTap: () => context.push('/forum/${p.id}'),
                  ),
              ]),
            AsyncError(:final error) => retryView(context, error, () => ref.invalidate(forumPostsProvider(_f))),
            _ => spinner,
          },
        ]),
      ),
    );
  }
}

class _Votes extends ConsumerStatefulWidget {
  const _Votes({required this.type, required this.id, required this.score, required this.myVote, required this.enabled});
  final String type, id;
  final int score, myVote;
  final bool enabled;
  @override
  ConsumerState<_Votes> createState() => _VotesState();
}

class _VotesState extends ConsumerState<_Votes> {
  late int _score = widget.score, _mine = widget.myVote;

  Future<void> _vote(int clicked) async {
    final v = nextVote(_mine, clicked);
    await guarded(context, () async {
      final r = await ref.read(apiClientProvider).put<Map<String, dynamic>>('/forum/${widget.type}/${widget.id}/vote', body: {'value': v});
      setState(() {
        _score = (r['score'] as num?)?.toInt() ?? _score;
        _mine = (r['myVote'] as num?)?.toInt() ?? v;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      IconButton(tooltip: l.forumUpvote, icon: Icon(Icons.arrow_upward, color: _mine == 1 ? cs.primary : null), onPressed: widget.enabled ? () => _vote(1) : null),
      Semantics(label: l.forumScore(_score), excludeSemantics: true, child: Text('$_score')),
      IconButton(tooltip: l.forumDownvote, icon: Icon(Icons.arrow_downward, color: _mine == -1 ? cs.error : null), onPressed: widget.enabled ? () => _vote(-1) : null),
    ]);
  }
}

Future<void> _report(BuildContext context, WidgetRef ref, String type, String id) async {
  final l = context.l10n;
  var reason = 'spam';
  final note = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(l.forumReport),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RadioGroup<String>(
              groupValue: reason,
              onChanged: (v) => set(() => reason = v ?? reason),
              child: Column(children: [for (final r in reportReasons) RadioListTile<String>(value: r, title: Text(reasonLabel(l, r)))]),
            ),
            TextField(controller: note, maxLength: 500, decoration: InputDecoration(labelText: l.forumReportReason)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.forumReport)),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  if (await guarded(context, () => ref.read(apiClientProvider).post<dynamic>('/forum/$type/$id/report', body: {'reason': reason, if (note.text.trim().isNotEmpty) 'note': note.text.trim()}))) {
    if (context.mounted) snack(context, l.forumReported);
  }
}

class ForumPostScreen extends ConsumerStatefulWidget {
  const ForumPostScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<ForumPostScreen> createState() => _ForumPostScreenState();
}

class _ForumPostScreenState extends ConsumerState<ForumPostScreen> {
  final _answer = TextEditingController();
  String _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _postAnswer() async {
    final l = context.l10n;
    if (_answer.text.trim().length < 2) return;
    setState(() => _busy = true);
    Map<String, dynamic>? r;
    await guarded(context, () async => r = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/forum/posts/${widget.id}/answers', idempotencyKey: _key, body: {'body': _answer.text.trim()}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (r == null) return;
    _answer.clear();
    _key = const Uuid().v4();
    if (r!['moderation'] == 'held_for_review') snack(context, l.forumHeld);
    ref.invalidate(forumPostProvider(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final auth = ref.watch(authProvider);
    final me = auth is SignedIn ? auth.me.id : null;
    final res = ref.watch(forumPostProvider(widget.id));
    final t = Theme.of(context).textTheme;
    String when(Map j) => DateFormat.yMMMd(lang).add_jm().format(DateTime.parse(j['createdAt'] as String).toLocal());
    return Scaffold(
      appBar: AppBar(title: Text(l.forumTitle)),
      body: switch (res) {
        AsyncData(value: final p) => () {
            final mine = me != null && p['userId'] == me;
            final locked = p['lockedAt'] != null;
            final answers = [for (final a in p['answers'] as List? ?? const []) (a as Map).cast<String, dynamic>()];
            return ListView(padding: const EdgeInsets.all(12), children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Votes(type: 'post', id: p['id'] as String, score: (p['score'] as num?)?.toInt() ?? 0, myVote: (p['myVote'] as num?)?.toInt() ?? 0, enabled: me != null && !mine),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p['title'] as String? ?? '', style: t.titleLarge),
                    Text('${(p['author'] as Map?)?['name'] ?? ''} · ${when(p)}${p['editedAt'] != null ? ' · ${l.forumEdited}' : ''}', style: t.bodySmall),
                    if (p['status'] == 'pending') Text(l.forumPending, style: t.bodySmall),
                    const SizedBox(height: 8),
                    SelectableText(p['body'] as String? ?? '', style: t.bodyLarge),
                    if ((p['tags'] as List? ?? const []).isNotEmpty) Wrap(spacing: 4, children: [for (final tag in p['tags'] as List) Chip(label: Text('#$tag'))]),
                    if (me != null && !mine) Align(alignment: Alignment.centerRight, child: TextButton.icon(icon: const Icon(Icons.flag_outlined), label: Text(l.forumReport), onPressed: () => _report(context, ref, 'post', p['id'] as String))),
                  ]),
                ),
              ]),
              const Divider(),
              Text(l.forumAnswers(answers.length), style: t.titleMedium),
              if (answers.isEmpty) Padding(padding: const EdgeInsets.all(12), child: Text(l.forumNoAnswers)),
              for (final a in answers)
                Card(
                  shape: a['accepted'] == true ? RoundedRectangleBorder(side: const BorderSide(color: Colors.green, width: 2), borderRadius: BorderRadius.circular(12)) : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _Votes(type: 'answer', id: a['id'] as String, score: (a['score'] as num?)?.toInt() ?? 0, myVote: (a['myVote'] as num?)?.toInt() ?? 0, enabled: me != null && a['userId'] != me),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (a['accepted'] == true) Text('✓ ${l.forumAccepted}', style: t.labelMedium?.copyWith(color: Colors.green)),
                          SelectableText(a['body'] as String? ?? '', style: t.bodyMedium),
                          Text('${(a['author'] as Map?)?['name'] ?? ''} · ${when(a)}', style: t.bodySmall),
                          OverflowBar(alignment: MainAxisAlignment.end, children: [
                            if (mine && a['accepted'] != true)
                              TextButton(
                                onPressed: () async {
                                  if (await guarded(context, () => ref.read(apiClientProvider).put<dynamic>('/forum/posts/${widget.id}/accepted', body: {'answerId': a['id']}))) {
                                    ref.invalidate(forumPostProvider(widget.id));
                                  }
                                },
                                child: Text(l.forumAccept),
                              ),
                            if (me != null && a['userId'] != me) TextButton(onPressed: () => _report(context, ref, 'answer', a['id'] as String), child: Text(l.forumReport)),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                ),
              const SizedBox(height: 12),
              if (locked)
                Text(l.forumLocked)
              else if (me == null)
                TextButton(onPressed: () => context.push('/sign-in?next=/forum/${widget.id}'), child: Text(l.forumSignInToAnswer))
              else ...[
                TextField(controller: _answer, minLines: 3, maxLines: 8, maxLength: 5000, decoration: InputDecoration(labelText: l.forumAnswer, border: const OutlineInputBorder())),
                Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: _busy ? null : _postAnswer, child: Text(l.forumPostAnswer))),
              ],
            ]);
          }(),
        AsyncError(:final error) => retryView(context, error, () => ref.invalidate(forumPostProvider(widget.id))),
        _ => spinner,
      },
    );
  }
}

class NewForumPostScreen extends ConsumerStatefulWidget {
  const NewForumPostScreen({super.key});
  @override
  ConsumerState<NewForumPostScreen> createState() => _NewForumPostScreenState();
}

class _NewForumPostScreenState extends ConsumerState<NewForumPostScreen> {
  final _title = TextEditingController(), _body = TextEditingController(), _tags = TextEditingController();
  String? _category;
  final _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _body, _tags]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (_category == null || _title.text.trim().length < 5 || _body.text.trim().length < 10) return snack(context, l.forumGuidelines);
    setState(() => _busy = true);
    Map<String, dynamic>? r;
    await guarded(context, () async {
      r = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/forum/posts', idempotencyKey: _key, body: {
        'categoryId': _category,
        'title': _title.text.trim(),
        'body': _body.text.trim(),
        'tags': parseTags(_tags.text),
        'locale': ref.read(settingsProvider).languageCode,
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (r == null) return;
    if (r!['moderation'] == 'held_for_review') snack(context, l.forumHeld);
    ref.invalidate(forumPostsProvider);
    context.pushReplacement('/forum/${r!['id']}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    if (ref.watch(authProvider) is! SignedIn) return Scaffold(appBar: AppBar(title: Text(l.forumNewPost)), body: signInPrompt(context, l.forumSignInToAnswer, '/forum/new'));
    final cats = (ref.watch(forumCategoriesProvider).value ?? const <ForumCategory>[]).where((c) => !c.locked).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.forumNewPost)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.forumGuidelines, style: Theme.of(context).textTheme.bodySmall),
        DropdownButtonFormField<String>(
          initialValue: _category,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.forumCategory),
          items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name.pick(lang)))],
          onChanged: (v) => setState(() => _category = v),
        ),
        TextField(controller: _title, maxLength: 200, decoration: InputDecoration(labelText: l.forumPostTitle)),
        TextField(controller: _body, minLines: 5, maxLines: 12, maxLength: 10000, decoration: InputDecoration(labelText: l.forumPostBody, border: const OutlineInputBorder())),
        TextField(controller: _tags, decoration: InputDecoration(labelText: l.forumTags)),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : _submit, child: Text(l.submit)),
      ]),
    );
  }
}
