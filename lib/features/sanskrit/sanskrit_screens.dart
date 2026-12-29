import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart' hide Block;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/saved_image.dart';
import '../../app/app.dart';
import '../../app/router.dart' show Routes;
import '../../core/config/app_config.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../auth/auth_controller.dart';
import 'exercise_view.dart';
import 'sanskrit_data.dart';
import 'sanskrit_models.dart';

Widget _async<T>(BuildContext context, AsyncValue<T> v, VoidCallback retry, Widget Function(T) data) => switch (v) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) => Center(
          child: Column(mainAxisSize: .min, children: [Text(errorMessage(context, error)), TextButton(onPressed: retry, child: Text(context.l10n.retry))]),
        ),
      _ => Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.loading)),
    };

void _snack(BuildContext context, Object e) {
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
}

Widget _signInCard(BuildContext context) => Card(
      child: ListTile(
        leading: const Icon(Icons.login),
        title: Text(context.l10n.signInToSave),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.signIn),
      ),
    );

String certificateUrl(Certificate c) => '${AppConfig.current.webBaseUrl}/certificates/${c.code}';

/// /sanskrit — word of the day, review, courses, certificates.
class SanskritHomeScreen extends ConsumerWidget {
  const SanskritHomeScreen({super.key, this.subject = 'sanskrit'});

  /// 'sanskrit' or 'hindi' (Hindi lessons share the course engine).
  final String subject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final hindi = subject == 'hindi';
    final word = hindi ? null : ref.watch(wordOfDayProvider).value;
    final srs = ref.watch(srsSummaryProvider).value;
    final progress = ref.watch(sanskritProgressProvider).value ?? const {};
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(hindi ? l.featHindi : l.featSanskrit), actions: [
        if (signedIn) IconButton(tooltip: l.certificates, icon: const Icon(Icons.workspace_premium_outlined), onPressed: () => context.push('/sanskrit/certificates')),
      ]),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(coursesProvider);
          ref.invalidate(sanskritProgressProvider);
          ref.invalidate(srsSummaryProvider);
          await ref.read(coursesProvider.future).catchError((_) => const <Course>[]);
        },
        child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (word != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: .start, children: [
                      Text(l.wordOfDay, style: t.labelLarge),
                      const SizedBox(height: 4),
                      Row(children: [
                        Expanded(child: Text(word.devanagari, style: t.headlineMedium)),
                        if (word.audioUrl != null) IconButton(tooltip: l.listenTarget, icon: const Icon(Icons.volume_up), onPressed: () => playUrl(ref, word.audioUrl!, word.devanagari)),
                      ]),
                      if (word.transliteration != null) Text(word.transliteration!, style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic)),
                      Text(word.meaning.pick(lang)),
                      if (word.example != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(word.example!, style: t.bodySmall)),
                    ]),
                  ),
                ),
              if (!signedIn) _signInCard(context),
              if (srs != null && srs.total > 0)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.style_outlined),
                    title: Text(l.reviewCards),
                    subtitle: Text(srs.due > 0 ? l.dueCount(srs.due) : l.noDue),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: srs.due > 0 ? () => context.push('/sanskrit/review') : null,
                  ),
                ),
              Padding(padding: const EdgeInsets.fromLTRB(4, 16, 4, 8), child: Text(l.courses, style: t.titleMedium)),
              _async(context, ref.watch(coursesProvider), () => ref.invalidate(coursesProvider), (all) {
                final courses = [for (final c in all) if (c.subject == subject) c];
                if (courses.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Text(l.emptyList, textAlign: TextAlign.center));
                return Column(children: [
                  for (final c in courses)
                    Card(
                      child: ListTile(
                        title: Text(c.title.pick(lang)),
                        subtitle: Column(crossAxisAlignment: .start, children: [
                          if (c.description != null) Text(c.description!.pick(lang), maxLines: 2, overflow: TextOverflow.ellipsis),
                          Text(l.lessonsCount(progress[c.id]?.total ?? c.lessons)),
                          if (progress[c.id] case final p? when p.total > 0)
                            Padding(padding: const EdgeInsets.only(top: 6), child: LinearProgressIndicator(value: p.completed / p.total)),
                        ]),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/sanskrit/course/${c.slug}'),
                      ),
                    ),
                ]);
              }),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// /sanskrit/course/:slug — units, lessons and tests.
class CourseScreen extends ConsumerWidget {
  const CourseScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final async = ref.watch(courseProvider(slug));
    return Scaffold(
      appBar: AppBar(title: Text(async.value?.course.title.pick(lang) ?? l.featSanskrit)),
      body: _async(context, async, () => ref.invalidate(courseProvider(slug)), (d) {
        final p = ref.watch(sanskritProgressProvider).value?[d.course.id];
        final t = Theme.of(context).textTheme;
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (d.course.description != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(d.course.description!.pick(lang))),
              if (p != null && p.total > 0) ...[
                LinearProgressIndicator(value: p.completed / p.total),
                const SizedBox(height: 8),
                if (p.nextId != null) FilledButton.icon(onPressed: () => context.push('/sanskrit/lesson/${p.nextId}'), icon: const Icon(Icons.play_arrow), label: Text(l.continueLabel)),
              ],
              for (final u in d.units) ...[
                Padding(padding: const EdgeInsets.fromLTRB(4, 16, 4, 4), child: Text(u.title.pick(lang), style: t.titleMedium)),
                for (final (i, ls) in u.lessons.indexed)
                  ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(ls.title.pick(lang)),
                    subtitle: ls.xp > 0 ? Text(l.xpEarned(ls.xp)) : null,
                    trailing: ls.id == p?.nextId ? const Icon(Icons.play_circle) : const Icon(Icons.chevron_right),
                    onTap: () => context.push('/sanskrit/lesson/${ls.id}'),
                  ),
              ],
              if (d.tests.isNotEmpty) ...[
                Padding(padding: const EdgeInsets.fromLTRB(4, 16, 4, 4), child: Text(l.tests, style: t.titleMedium)),
                for (final ts in d.tests)
                  Card(
                    child: ListTile(
                      leading: Icon(ts.certificate ? Icons.workspace_premium : Icons.quiz_outlined),
                      title: Text(ts.title.pick(lang)),
                      subtitle: Text(l.passingScore(ts.passingScore)),
                      trailing: Text(l.takeTest),
                      onTap: () => context.push('/sanskrit/test/${ts.id}'),
                    ),
                  ),
              ],
            ]),
          ),
        ]);
      }),
    );
  }
}

class _BlockView extends ConsumerWidget {
  const _BlockView(this.b);
  final Block b;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final child = switch (b.type) {
      'example' => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              if (b.devanagari != null) Text(b.devanagari!, style: t.headlineSmall, textAlign: TextAlign.center),
              if (b.transliteration != null) Text(b.transliteration!, style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic), textAlign: TextAlign.center),
              if (b.meaning != null) Text(b.meaning!.pick(lang), textAlign: TextAlign.center),
            ]),
          ),
        ),
      'audio' when b.url != null => OutlinedButton.icon(
          onPressed: () => playUrl(ref, b.url!, b.caption?.pick(lang) ?? l.featSanskrit),
          icon: const Icon(Icons.volume_up),
          label: Text(b.caption?.pick(lang) ?? l.listenTarget),
        ),
      'image' when b.url != null => Column(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SavedImage(b.url!, semanticLabel: b.caption?.pick(lang), errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 48)),
          ),
          if (b.caption != null) Text(b.caption!.pick(lang), style: t.bodySmall),
        ]),
      'video' when b.url != null => OutlinedButton.icon(
          onPressed: () => launchUrl(Uri.parse(b.url!), mode: LaunchMode.externalApplication),
          icon: const Icon(Icons.ondemand_video),
          label: Text(b.caption?.pick(lang) ?? 'Video'),
        ),
      _ => Text(b.body?.pick(lang) ?? '', style: t.bodyLarge),
    };
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
  }
}

/// /sanskrit/lesson/:id — read, then do exercises one by one, then complete.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  int _step = -1; // -1 = reading, then exercise index, == length → done
  Object? _value;
  String? _recordingKey;
  AnswerResult? _result;
  bool _busy = false;
  int? _xp;

  void _next(Lesson lesson) {
    setState(() {
      _step++;
      _value = null;
      _recordingKey = null;
      _result = null;
    });
    if (_step >= lesson.exercises.length) _complete();
  }

  Future<void> _complete() async {
    if (ref.read(authProvider) is! SignedIn) return setState(() => _xp = 0);
    try {
      final xp = await ref.read(sanskritApiProvider).completeLesson(widget.id);
      if (mounted) setState(() => _xp = xp);
    } catch (e) {
      if (mounted) {
        setState(() => _xp = 0);
        _snack(context, e);
      }
    }
  }

  Future<void> _check(Exercise ex) async {
    setState(() => _busy = true);
    try {
      final r = await ref.read(sanskritApiProvider).answer(ex.id, answerFor(ex, _value), recordingKey: _recordingKey);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) _snack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final async = ref.watch(lessonProvider(widget.id));
    return Scaffold(
      appBar: AppBar(title: Text(async.value?.title.pick(lang) ?? l.featSanskrit)),
      body: _async(context, async, () => ref.invalidate(lessonProvider(widget.id)), (lesson) {
        final n = lesson.exercises.length;
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        Widget content;
        Widget? action;
        if (_step < 0) {
          content = Column(crossAxisAlignment: .stretch, children: [
            for (final b in lesson.blocks) _BlockView(b),
            if (lesson.attribution != null) Text(lesson.attribution!, style: t.bodySmall),
          ]);
          action = FilledButton(onPressed: () => n == 0 ? _next(lesson) : setState(() => _step = 0), child: Text(n == 0 ? l.continueLabel : l.startLesson));
        } else if (_step >= n) {
          content = Column(children: [
            const SizedBox(height: 32),
            Icon(Icons.celebration, size: 64, color: cs.primary),
            const SizedBox(height: 12),
            Text(l.lessonComplete, style: t.headlineSmall, textAlign: TextAlign.center),
            if (_xp == null) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()) else if (_xp! > 0) Text(l.xpEarned(_xp!), style: t.titleLarge?.copyWith(color: cs.primary)),
            if (!signedIn) Padding(padding: const EdgeInsets.only(top: 16), child: _signInCard(context)),
          ]);
          action = FilledButton(onPressed: () => context.pop(), child: Text(l.continueLabel));
        } else {
          final ex = lesson.exercises[_step];
          final r = _result;
          final selfGraded = ex.type == ExerciseType.flashcard;
          content = Column(crossAxisAlignment: .stretch, children: [
            LinearProgressIndicator(value: _step / n),
            const SizedBox(height: 16),
            ExerciseView(
              key: ValueKey(ex.id),
              exercise: ex,
              value: _value,
              disabled: r != null || _busy,
              onChanged: (v) {
                setState(() => _value = v);
                if (selfGraded && signedIn) _check(ex);
              },
              onRecording: (k) => _recordingKey = k,
            ),
            if (r != null && !selfGraded)
              Card(
                color: r.correct ? cs.primaryContainer : cs.errorContainer,
                child: ListTile(
                  leading: Icon(r.correct ? Icons.check_circle : Icons.cancel),
                  title: Text(r.correct ? l.correctAnswer : l.wrongAnswer),
                  subtitle: r.explanation == null ? null : Text(r.explanation!.pick(lang)),
                  trailing: r.xp > 0 ? Text(l.xpEarned(r.xp)) : null,
                ),
              ),
          ]);
          final done = r != null || (selfGraded && _value != null) || !signedIn && canCheck(ex, _value);
          action = done
              ? FilledButton(onPressed: _busy ? null : () => _next(lesson), child: Text(l.continueLabel))
              : FilledButton(onPressed: !canCheck(ex, _value) || _busy ? null : () => _check(ex), child: Text(l.check));
          if (!signedIn && _step == 0) content = Column(crossAxisAlignment: .stretch, children: [_signInCard(context), content]);
        }
        return Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [ContentWidth(child: content)])),
          SafeArea(top: false, child: ContentWidth(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: SizedBox(width: double.infinity, child: action)))),
        ]);
      }),
    );
  }
}

/// /sanskrit/test/:id — answer all, submit, see score and certificate.
class TestScreen extends ConsumerStatefulWidget {
  const TestScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends ConsumerState<TestScreen> {
  final _values = <String, Object?>{};
  bool _busy = false;
  ({int score, bool passed, Certificate? certificate, int xp})? _result;

  Future<void> _submit(SanskritTest test) async {
    setState(() => _busy = true);
    try {
      final r = await ref.read(sanskritApiProvider).submitTest(test.id, [
        for (final ex in test.exercises) (exerciseId: ex.id, answer: canCheck(ex, _values[ex.id]) ? answerFor(ex, _values[ex.id]) : null),
      ]);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) _snack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final async = ref.watch(testProvider(widget.id));
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(async.value?.title.pick(lang) ?? l.tests)),
      body: _async(context, async, () => ref.invalidate(testProvider(widget.id)), (test) {
        final r = _result;
        if (r != null) {
          return ListView(padding: const EdgeInsets.symmetric(vertical: 32), children: [
            ContentWidth(
              child: Column(children: [
                Icon(r.passed ? Icons.emoji_events : Icons.refresh, size: 64, color: r.passed ? cs.primary : cs.error),
                Text(r.passed ? l.testPassed : l.testFailed, style: t.headlineSmall, textAlign: TextAlign.center),
                Text(l.scorePercent(r.score), style: t.displaySmall),
                if (r.xp > 0) Text(l.xpEarned(r.xp), style: t.titleMedium?.copyWith(color: cs.primary)),
                if (r.certificate case final c?) Padding(padding: const EdgeInsets.only(top: 16), child: CertificateCard(cert: c)),
                const SizedBox(height: 16),
                if (!r.passed) FilledButton(onPressed: () => setState(() {
                      _result = null;
                      _values.clear();
                    }), child: Text(l.retry)),
                TextButton(onPressed: () => context.pop(), child: Text(l.continueLabel)),
              ]),
            ),
          ]);
        }
        final answered = test.exercises.where((e) => canCheck(e, _values[e.id])).length;
        return Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
              ContentWidth(
                child: Column(crossAxisAlignment: .stretch, children: [
                  if (!signedIn) _signInCard(context),
                  Text(l.passingScore(test.passingScore), style: t.bodyMedium),
                  for (final (i, ex) in test.exercises.indexed)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: .stretch, children: [
                          Text('${i + 1}/${test.exercises.length}', style: t.labelSmall),
                          ExerciseView(key: ValueKey(ex.id), exercise: ex, value: _values[ex.id], disabled: _busy, onChanged: (v) => setState(() => _values[ex.id] = v)),
                        ]),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
          SafeArea(
            top: false,
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: !signedIn || _busy || answered == 0 ? null : () => _submit(test),
                    child: Text('${l.check} ($answered/${test.exercises.length})'),
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

/// /sanskrit/review — SRS cards due today.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});
  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int _i = 0;
  bool _busy = false;

  Future<void> _grade(SrsCard c, int g) async {
    setState(() => _busy = true);
    try {
      await ref.read(sanskritApiProvider).review(c.cardId, g);
      if (mounted) setState(() => _i++);
    } catch (e) {
      if (mounted) _snack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.reviewCards)),
      body: _async(context, ref.watch(srsDueProvider), () => ref.invalidate(srsDueProvider), (cards) {
        if (_i >= cards.length) {
          return Center(
            child: Column(mainAxisSize: .min, children: [
              const Icon(Icons.done_all, size: 56),
              Padding(padding: const EdgeInsets.all(12), child: Text(l.noDue)),
              FilledButton(onPressed: () => context.pop(), child: Text(l.continueLabel)),
            ]),
          );
        }
        final c = cards[_i];
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              LinearProgressIndicator(value: _i / cards.length),
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.dueCount(cards.length - _i), textAlign: TextAlign.end)),
              CardFace(key: ValueKey(c.cardId), front: c.front, back: c.back.pick(lang), translit: c.transliteration, audioUrl: c.audioUrl, disabled: _busy, onGrade: (g) => _grade(c, g)),
            ]),
          ),
        ]);
      }),
    );
  }
}

class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key, required this.cert});
  final Certificate cert;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final url = certificateUrl(cert);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: .stretch, children: [
          Row(children: [
            Icon(Icons.workspace_premium, color: Theme.of(context).colorScheme.primary, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: .start, children: [
                Text(cert.title, style: t.titleMedium),
                Text(cert.recipientName),
                Text('${l.scorePercent(cert.score)} · ${MaterialLocalizations.of(context).formatMediumDate(cert.issuedAt.toLocal())}', style: t.bodySmall),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          SelectableText(l.verifyAt(url), style: t.bodySmall),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            TextButton.icon(
              onPressed: () => SharePlus.instance.share(ShareParams(text: '${cert.title} — ${l.verifyAt(url)}', subject: cert.title)),
              icon: const Icon(Icons.share),
              label: Text(l.share),
            ),
            if (cert.downloadUrl != null)
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(cert.downloadUrl!), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.download),
                label: Text(l.download),
              ),
          ]),
        ]),
      ),
    );
  }
}

/// /sanskrit/certificates
class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.certificates)),
      body: _async(context, ref.watch(certificatesProvider), () => ref.invalidate(certificatesProvider), (certs) {
        if (certs.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.emptyList, textAlign: TextAlign.center)));
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(child: Column(crossAxisAlignment: .stretch, children: [for (final c in certs) CertificateCard(cert: c)])),
        ]);
      }),
    );
  }
}
