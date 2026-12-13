import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'quiz_data.dart' hide Badge;
import 'quiz_data.dart' as q show Badge;

String difficultyLabel(AppLocalizations l, String? d) => switch (d) {
      'easy' => l.quizDifficultyEasy,
      'medium' => l.quizDifficultyMedium,
      'hard' => l.quizDifficultyHard,
      _ => '',
    };

Widget _retry(BuildContext context, Object e, VoidCallback f) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(errorMessage(context, e), textAlign: TextAlign.center),
          TextButton(onPressed: f, child: Text(context.l10n.retry)),
        ]),
      ),
    );

const _spinner = Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));

class _SignInGate extends StatelessWidget {
  const _SignInGate(this.title, this.next);
  final String title, next;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l.quizSignIn, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => context.push('/sign-in?next=$next'), child: Text(l.signInTitle)),
          ]),
        ),
      ),
    );
  }
}

/// Level, XP progress, streak and badges.
class XpCard extends ConsumerWidget {
  const XpCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(gameProfileProvider).value;
    if (p == null) return const SizedBox.shrink();
    final prog = levelProgress(p.xp);
    final t = Theme.of(context).textTheme;
    final earned = p.badges.where((b) => b.earned).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(l.quizLevel(prog.level), style: t.titleLarge)),
            Text(l.quizXpTotal(p.xp), style: t.titleMedium),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: prog.ratio.clamp(0, 1).toDouble(), minHeight: 8, borderRadius: BorderRadius.circular(4), semanticsLabel: l.quizToNext(prog.toNext)),
          const SizedBox(height: 4),
          Text(l.quizToNext(prog.toNext), style: t.bodySmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            Chip(avatar: const Icon(Icons.local_fire_department, size: 18), label: Text(l.quizStreak(p.quizStreak.current))),
            ActionChip(avatar: const Icon(Icons.military_tech, size: 18), label: Text(l.quizBadgeCount(earned, p.badges.length)), onPressed: () => context.push('/quiz/badges')),
          ]),
        ]),
      ),
    );
  }
}

class QuizHomeScreen extends ConsumerStatefulWidget {
  const QuizHomeScreen({super.key});
  @override
  ConsumerState<QuizHomeScreen> createState() => _QuizHomeScreenState();
}

class _QuizHomeScreenState extends ConsumerState<QuizHomeScreen> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInGate(l.quizTitle, '/quiz');
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final daily = ref.watch(dailyQuizProvider);
    final cats = ref.watch(quizCategoriesProvider).value ?? const <QuizCategory>[];
    final topics = ref.watch(quizTopicsProvider(_category));
    return Scaffold(
      appBar: AppBar(title: Text(l.quizTitle), actions: [
        IconButton(tooltip: l.quizHistory, icon: const Icon(Icons.history), onPressed: () => context.push('/quiz/history')),
        IconButton(tooltip: l.quizLeaderboards, icon: const Icon(Icons.leaderboard_outlined), onPressed: () => context.push('/quiz/leaderboards')),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(gameProfileProvider);
          ref.invalidate(dailyQuizProvider);
          await ref.refresh(quizTopicsProvider(_category).future).catchError((_) => const <QuizInfo>[]);
        },
        child: ListView(padding: const EdgeInsets.all(12), children: [
          Text(l.quizSubtitle, style: t.bodyMedium),
          const SizedBox(height: 8),
          const XpCard(),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: switch (daily) {
              AsyncData(value: final d?) => ListTile(
                  leading: const Icon(Icons.today),
                  title: Text(l.quizDaily),
                  subtitle: Text('${d.title.pick(lang)} · ${l.quizQuestions(d.questionCount)}'),
                  trailing: FilledButton(onPressed: () => context.push('/quiz/play/${d.id}'), child: Text(l.quizStart)),
                ),
              AsyncData() => ListTile(leading: const Icon(Icons.today), title: Text(l.quizNoDaily)),
              AsyncError(:final error) => ListTile(title: Text(errorMessage(context, error)), trailing: TextButton(onPressed: () => ref.invalidate(dailyQuizProvider), child: Text(l.retry))),
              _ => const LinearProgressIndicator(),
            },
          ),
          const SizedBox(height: 12),
          Text(l.quizTopics, style: t.titleMedium),
          if (cats.isNotEmpty)
            Wrap(spacing: 6, children: [
              ChoiceChip(label: Text(l.festivalsAll), selected: _category == null, onSelected: (_) => setState(() => _category = null)),
              for (final c in cats) ChoiceChip(label: Text(c.name.pick(lang)), selected: _category == c.id, onSelected: (_) => setState(() => _category = c.id)),
            ]),
          switch (topics) {
            AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Text(l.quizNoTopics, textAlign: TextAlign.center)),
            AsyncData(:final value) => Column(children: [
                for (final x in value)
                  ListTile(
                    leading: const Icon(Icons.quiz_outlined),
                    title: Text(x.title.pick(lang)),
                    subtitle: Text([
                      l.quizQuestions(x.questionCount),
                      if (difficultyLabel(l, x.difficulty).isNotEmpty) difficultyLabel(l, x.difficulty),
                      if (x.timeLimitSeconds != null) l.quizTimed((x.timeLimitSeconds! / 60).ceil()),
                    ].join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/quiz/play/${x.id}'),
                  ),
              ]),
            AsyncError(:final error) => _retry(context, error, () => ref.invalidate(quizTopicsProvider(_category))),
            _ => _spinner,
          },
        ]),
      ),
    );
  }
}

/// Starts an attempt, asks each question (optionally timed), submits and shows the review.
class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  late Future<Attempt> _attempt = _start();
  final _choices = <String, int>{};
  int _i = 0;
  QuizResult? _result;
  Object? _submitError;
  bool _busy = false;
  Timer? _timer;
  DateTime? _started;
  int? _left;

  Future<Attempt> _start() async {
    final a = Attempt.fromJson(await ref.read(apiClientProvider).post<Map<String, dynamic>>('/quiz/${widget.id}/start'));
    if (a.timeLimitSeconds != null) {
      _started = DateTime.now();
      _left = a.timeLimitSeconds;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final left = a.timeLimitSeconds! - DateTime.now().difference(_started!).inSeconds;
        if (!mounted) return;
        setState(() => _left = left < 0 ? 0 : left);
        if (left <= 0) {
          _timer?.cancel();
          _submit(a);
        }
      });
    }
    return a;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _submit(Attempt a) async {
    if (_busy || _result != null) return;
    setState(() {
      _busy = true;
      _submitError = null;
    });
    try {
      final r = QuizResult.fromJson(await ref.read(apiClientProvider).post<Map<String, dynamic>>('/quiz/attempts/${a.id}/submit', body: {'answers': answersPayload(a.questions, _choices)}));
      _timer?.cancel();
      ref.invalidate(gameProfileProvider);
      ref.invalidate(quizHistoryProvider);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _submitError = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInGate(l.quizTitle, '/quiz/play/${widget.id}');
    final lang = ref.watch(settingsProvider).languageCode;
    return FutureBuilder<Attempt>(
      future: _attempt,
      builder: (context, snap) {
        final a = snap.data;
        return Scaffold(
          appBar: AppBar(title: Text(a?.title.pick(lang) ?? l.quizTitle), actions: [
            if (_left != null && _result == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Semantics(liveRegion: (_left ?? 0) <= 10, child: Text(l.quizTimeLeft(_left!), style: TextStyle(color: (_left ?? 99) <= 10 ? Theme.of(context).colorScheme.error : null))),
                ),
              ),
          ]),
          body: snap.hasError
              ? _retry(context, snap.error!, () => setState(() => _attempt = _start()))
              : a == null
                  ? _spinner
                  : _result != null
                      ? _ResultView(attempt: a, result: _result!, choices: _choices, onRetry: () => setState(() {
                            _result = null;
                            _choices.clear();
                            _i = 0;
                            _attempt = _start();
                          }))
                      : _questionView(context, a, lang),
        );
      },
    );
  }

  Widget _questionView(BuildContext context, Attempt a, String lang) {
    final l = context.l10n;
    if (a.questions.isEmpty) return Center(child: Text(l.emptyList));
    final q = a.questions[_i];
    final last = _i == a.questions.length - 1;
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (_i == 0) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.quizRules, style: t.bodySmall)),
      Text(l.quizQuestion(_i + 1, a.questions.length), style: t.labelLarge),
      LinearProgressIndicator(value: (_i + 1) / a.questions.length),
      const SizedBox(height: 16),
      Text(q.text.pick(lang), style: t.titleLarge),
      const SizedBox(height: 12),
      RadioGroup<int>(
        groupValue: _choices[q.id],
        onChanged: (v) => setState(() => v == null ? _choices.remove(q.id) : _choices[q.id] = v),
        child: Column(children: [
          for (var o = 0; o < q.options.length; o++)
            Card(
              child: RadioListTile<int>(value: o, title: Text(q.options[o].pick(lang))),
            ),
        ]),
      ),
      if (q.attribution != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(q.attribution!, style: t.bodySmall)),
      const SizedBox(height: 8),
      Text(l.quizAnswered(_choices.length, a.questions.length), style: t.bodySmall),
      if (_submitError != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(errorMessage(context, _submitError!), style: TextStyle(color: Theme.of(context).colorScheme.error))),
      const SizedBox(height: 16),
      OverflowBar(alignment: _i > 0 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.end, overflowAlignment: OverflowBarAlignment.end, overflowSpacing: 8, children: [
        if (_i > 0) OutlinedButton(onPressed: () => setState(() => _i--), child: Text(l.previous)),
        last
            ? FilledButton(onPressed: _busy ? null : () => _submit(a), child: Text(l.quizFinish))
            : FilledButton(onPressed: () => setState(() => _i++), child: Text(l.next)),
      ]),
    ]);
  }
}

class _ResultView extends ConsumerWidget {
  const _ResultView({required this.attempt, required this.result, required this.choices, required this.onRetry});
  final Attempt attempt;
  final QuizResult result;
  final Map<String, int> choices;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final byId = {for (final r in result.results) r.questionId: r};
    return ListView(padding: const EdgeInsets.all(16), children: [
      Semantics(
        liveRegion: true,
        child: Column(children: [
          Text('${percent(result.correct, result.total)}%', style: t.displayMedium),
          Text(l.quizResult(result.correct, result.total), style: t.titleMedium),
          const SizedBox(height: 4),
          Text(result.late ? l.quizLate : (result.xp > 0 ? l.quizXpEarned(result.xp) : l.quizNoXp), style: t.titleSmall?.copyWith(color: cs.primary)),
          if (result.streak.current > 0) Text(l.quizStreak(result.streak.current), style: t.bodySmall),
        ]),
      ),
      if (result.newBadges.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(l.quizNewBadges, style: t.titleMedium),
        for (final b in result.newBadges) _BadgeTile(b),
      ],
      const SizedBox(height: 16),
      OverflowBar(alignment: MainAxisAlignment.spaceBetween, overflowAlignment: OverflowBarAlignment.end, overflowSpacing: 8, children: [
        OutlinedButton(onPressed: onRetry, child: Text(l.quizRetry)),
        FilledButton(onPressed: () => context.pop(), child: Text(l.quizMore)),
      ]),
      const SizedBox(height: 16),
      Text(l.quizReview, style: t.titleMedium),
      for (final q in attempt.questions)
        if (byId[q.id] case final r?)
          Card(
            child: ListTile(
              leading: Icon(r.correct ? Icons.check_circle : Icons.cancel, color: r.correct ? Colors.green : cs.error, semanticLabel: r.correct ? '✓' : '✗'),
              title: Text(q.text.pick(lang)),
              subtitle: Text([
                r.choice == null ? l.quizSkipped : l.quizYourAnswer(q.options[r.choice!].pick(lang)),
                if (!r.correct && r.correctIndex < q.options.length) l.quizCorrectAnswer(q.options[r.correctIndex].pick(lang)),
                if (r.explanation != null) r.explanation!.pick(lang),
              ].join('\n')),
            ),
          ),
    ]);
  }
}

class _BadgeTile extends ConsumerWidget {
  const _BadgeTile(this.b);
  final q.Badge b;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final cs = Theme.of(context).colorScheme;
    final at = b.awardedAt == null ? null : DateTime.tryParse(b.awardedAt!);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: b.earned ? cs.tertiaryContainer : cs.surfaceContainerHighest,
        child: Icon(b.earned ? Icons.military_tech : Icons.lock_outline, color: b.earned ? cs.onTertiaryContainer : cs.outline),
      ),
      title: Text(b.name.pick(lang)),
      subtitle: Text([
        if (b.description != null) b.description!.pick(lang),
        b.earned ? (at == null ? '' : l.quizEarnedOn(DateFormat.yMMMd(lang).format(at.toLocal()))) : l.quizLocked,
      ].where((s) => s.isNotEmpty).join('\n')),
    );
  }
}

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInGate(l.quizBadges, '/quiz/badges');
    final p = ref.watch(gameProfileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.quizBadges)),
      body: switch (p) {
        AsyncData(value: final v?) when v.badges.isEmpty => Center(child: Text(l.quizNoBadges)),
        AsyncData(value: final v?) => ListView(children: [
            const Padding(padding: EdgeInsets.all(12), child: XpCard()),
            for (final b in [...v.badges]..sort((a, b) => (a.earned == b.earned) ? 0 : (a.earned ? -1 : 1))) _BadgeTile(b),
          ]),
        AsyncError(:final error) => _retry(context, error, () => ref.invalidate(gameProfileProvider)),
        _ => _spinner,
      },
    );
  }
}

class QuizHistoryScreen extends ConsumerWidget {
  const QuizHistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(authProvider) is! SignedIn) return _SignInGate(l.quizHistory, '/quiz/history');
    final lang = ref.watch(settingsProvider).languageCode;
    final h = ref.watch(quizHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.quizHistory)),
      body: switch (h) {
        AsyncData(:final value) when value.isEmpty => Center(child: Text(l.quizNoHistory)),
        AsyncData(:final value) => ListView(children: [
            for (final x in value)
              ListTile(
                title: Text(x.title.pick(lang)),
                subtitle: Text([
                  l.quizResult(x.correct, x.total),
                  if (DateTime.tryParse(x.completedAt) case final d?) DateFormat.yMMMd(lang).format(d.toLocal()),
                ].join(' · ')),
                trailing: Text(x.xp > 0 ? l.quizXpEarned(x.xp) : '${percent(x.correct, x.total)}%'),
                onTap: x.quizId.isEmpty ? null : () => context.push('/quiz/play/${x.quizId}'),
              ),
          ]),
        AsyncError(:final error) => _retry(context, error, () => ref.invalidate(quizHistoryProvider)),
        _ => _spinner,
      },
    );
  }
}

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  String _source = 'quiz', _period = 'week';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final board = ref.watch(leaderboardProvider((_source, _period)));
    final nf = NumberFormat.decimalPattern(ref.watch(settingsProvider).languageCode);
    return Scaffold(
      appBar: AppBar(title: Text(l.quizLeaderboards)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [ButtonSegment(value: 'quiz', label: Text(l.leaderboardQuiz)), ButtonSegment(value: 'sanskrit', label: Text(l.leaderboardSanskrit))],
          selected: {_source},
          onSelectionChanged: (v) => setState(() => _source = v.first),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [ButtonSegment(value: 'week', label: Text(l.leaderboardWeek)), ButtonSegment(value: 'all', label: Text(l.leaderboardAll))],
          selected: {_period},
          onSelectionChanged: (v) => setState(() => _period = v.first),
        ),
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.quizBoardNote, style: Theme.of(context).textTheme.bodySmall)),
        switch (board) {
          AsyncData(:final value) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(value.me == null ? l.quizNotRanked : l.quizYourRank(value.me!.rank, value.me!.xp)),
                ),
              ),
              if (value.entries.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.quizEmptyBoard, textAlign: TextAlign.center)),
              for (final e in value.entries)
                ListTile(
                  tileColor: e.isMe ? cs.primaryContainer : null,
                  leading: CircleAvatar(child: Text(nf.format(e.rank))),
                  title: Text(e.isMe ? '${e.name} (${l.leaderboardYou})' : e.name),
                  trailing: Text(l.quizXpTotal(e.xp)),
                ),
            ]),
          AsyncError(:final error) => _retry(context, error, () => ref.invalidate(leaderboardProvider((_source, _period)))),
          _ => _spinner,
        },
      ]),
    );
  }
}
