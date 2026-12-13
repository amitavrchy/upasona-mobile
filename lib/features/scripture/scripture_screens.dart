import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_text.dart';
import '../auth/auth_controller.dart';
import 'scripture_data.dart';
import 'scripture_models.dart';

Widget _async<T>(BuildContext context, AsyncValue<T> v, VoidCallback retry, Widget Function(T) data) => switch (v) {
      AsyncData(:final value) => data(value),
      AsyncError(:final error) => Center(
          child: Column(mainAxisSize: .min, children: [Text(errorMessage(context, error)), TextButton(onPressed: retry, child: Text(context.l10n.retry))]),
        ),
      _ => Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.loading)),
    };

Future<void> _run(BuildContext context, Future<void> Function() fn) async {
  try {
    await fn();
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
  }
}

/// /scripture — texts, my plans, continue reading.
class ScriptureHomeScreen extends ConsumerWidget {
  const ScriptureHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final enrollments = ref.watch(enrollmentsProvider).value ?? const <Enrollment>[];
    final progress = ref.watch(progressProvider).value;
    final last = progress?['lastRead'] as Map?;
    final readByText = {for (final t in (progress?['texts'] as List? ?? const [])) (t as Map)['textId']: (t['read'] as num).toInt()};
    return Scaffold(
      appBar: AppBar(title: Text(l.featScripture), actions: [
        IconButton(tooltip: l.search, icon: const Icon(Icons.search), onPressed: () => context.push('/scripture/search')),
        if (signedIn) IconButton(tooltip: l.bookmarks, icon: const Icon(Icons.bookmarks_outlined), onPressed: () => context.push('/scripture/bookmarks')),
      ]),
      body: _async(context, ref.watch(textsProvider), () => ref.invalidate(textsProvider), (texts) {
        final slugById = {for (final t in texts) t.id: t.slug};
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (last != null && slugById[last['textId']] != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.auto_stories),
                    title: Text(l.continueReading),
                    subtitle: Text('${texts.firstWhere((t) => t.id == last['textId']).title.pick(lang)} ${last['chapter']}.${last['number']}'),
                    onTap: () => context.push('/scripture/${slugById[last['textId']]}/${last['chapter']}'),
                  ),
                ),
              if (enrollments.isNotEmpty) ...[
                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.myPlans, style: Theme.of(context).textTheme.titleMedium)),
                for (final e in enrollments)
                  Card(
                    child: ListTile(
                      title: Text(e.planTitle.pick(lang)),
                      subtitle: Column(crossAxisAlignment: .start, children: [
                        Text('${l.dayN(e.currentDay)} · ${l.planProgress((e.progress * 100).round())}${e.todayDone ? ' · ${l.dayDone}' : ''}'),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: e.progress.clamp(0, 1)),
                      ]),
                      onTap: () => context.push('/scripture/plan/${e.id}'),
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              for (final t in texts)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book),
                    title: Text(t.title.pick(lang)),
                    subtitle: Text([
                      l.versesCount(t.verseCount),
                      if (readByText[t.id] != null) l.readCount(readByText[t.id]!, t.verseCount),
                    ].join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/scripture/${t.slug}'),
                  ),
                ),
              if (texts.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.emptyList, textAlign: TextAlign.center)),
            ]),
          ),
        ]);
      }),
    );
  }
}

/// /scripture/:slug — chapters and plans.
class TextScreen extends ConsumerWidget {
  const TextScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final detail = ref.watch(textDetailProvider(slug));
    final enrolled = ref.watch(enrollmentsProvider).value ?? const <Enrollment>[];
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.text.title.pick(lang) ?? l.featScripture)),
      body: _async(context, detail, () => ref.invalidate(textDetailProvider(slug)), (d) {
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              if (d.text.description != null) Text(d.text.description!.pick(lang)),
              if (d.plans.isNotEmpty) ...[
                Padding(padding: const EdgeInsets.only(top: 16, bottom: 8), child: Text(l.plans, style: Theme.of(context).textTheme.titleMedium)),
                for (final p in d.plans)
                  Card(
                    child: ListTile(
                      title: Text(p.title.pick(lang)),
                      subtitle: Text([l.dayN(p.days), if (p.description != null) p.description!.pick(lang)].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: ref.watch(authProvider) is! SignedIn || enrolled.any((e) => e.planTitle.pick('en') == p.title.pick('en'))
                          ? null
                          : FilledButton.tonal(onPressed: () => _run(context, () => ref.read(scriptureActionsProvider).enroll(p.id)), child: Text(l.startPlan)),
                    ),
                  ),
              ],
              Padding(padding: const EdgeInsets.only(top: 16, bottom: 8), child: Text(l.chapters, style: Theme.of(context).textTheme.titleMedium)),
              for (final c in d.chapters)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text('${c.number}')),
                  title: Text(c.title?.pick(lang) ?? l.chapterN(c.number)),
                  subtitle: Text(l.versesCount(c.verseCount)),
                  onTap: () => context.push('/scripture/$slug/${c.number}'),
                ),
              if (d.text.attribution != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(d.text.attribution!, style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]);
      }),
    );
  }
}

/// One verse: Devanagari, transliteration, translation; word meanings and commentary on expand;
/// bookmark, note, play.
class VerseCard extends ConsumerWidget {
  const VerseCard({super.key, required this.verse, this.onPlay});
  final Verse verse;
  final VoidCallback? onPlay;

  Future<void> _editNote(BuildContext context, WidgetRef ref, String? current) async {
    final l = context.l10n;
    final text = await showDialog<String>(context: context, builder: (_) => _NoteDialog(initial: current ?? ''));
    if (text != null && context.mounted) await _run(context, () => ref.read(scriptureActionsProvider).saveNote(verse.id, text));
    if (context.mounted && text != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saved)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final marked = ref.watch(bookmarkedProvider).contains(verse.id);
    final note = ref.watch(notesProvider)[verse.id]?['body'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(crossAxisAlignment: .stretch, children: [
          Row(children: [
            Text(verse.ref, style: t.labelLarge),
            const Spacer(),
            if (verse.audioUrl != null && onPlay != null) IconButton(tooltip: l.play, icon: const Icon(Icons.play_circle_outline), onPressed: onPlay),
            if (signedIn) ...[
              IconButton(
                tooltip: marked ? l.removeBookmark : l.bookmark,
                icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
                onPressed: () => _run(context, () => ref.read(scriptureActionsProvider).toggleBookmark(verse.id)),
              ),
              IconButton(tooltip: l.addNote, icon: Icon(note == null ? Icons.note_add_outlined : Icons.sticky_note_2), onPressed: () => _editNote(context, ref, note)),
            ],
          ]),
          SelectableText(verse.devanagari, style: t.titleLarge?.copyWith(height: 1.6)),
          if (verse.transliteration != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(verse.transliteration!.pick(lang), style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic))),
          if (verse.translation != null) Padding(padding: const EdgeInsets.only(top: 8), child: SelectableText(verse.translation!.pick(lang), style: t.bodyLarge)),
          if (note != null)
            Container(
              margin: const EdgeInsets.only(top: 8, right: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(8)),
              child: Text(note),
            ),
          if (verse.wordMeanings.isNotEmpty || verse.commentaries.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              title: Text([if (verse.wordMeanings.isNotEmpty) l.wordMeanings, if (verse.commentaries.isNotEmpty) l.commentary].join(' · '), style: t.labelLarge),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (verse.wordMeanings.isNotEmpty)
                  Wrap(spacing: 12, runSpacing: 4, children: [for (final w in verse.wordMeanings) Text('${w.word} — ${w.meaning.pick(lang)}')]),
                for (final c in verse.commentaries)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 8),
                    child: Column(crossAxisAlignment: .start, children: [Text(c.author, style: t.titleSmall), Text(c.body.pick(lang))]),
                  ),
                const SizedBox(height: 8),
              ],
            ),
        ]),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});
  final String initial;
  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _c = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.note),
      content: TextField(controller: _c, autofocus: true, minLines: 3, maxLines: 8, maxLength: 5000),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _c.text), child: Text(l.save)),
      ],
    );
  }
}

List<AudioTrack> _tracks(List<Verse> verses, String title) => [
      for (final v in verses)
        if (v.audioUrl != null) AudioTrack(id: 'verse:${v.id}', url: v.audioUrl!, title: '$title ${v.ref}', kind: AudioSourceKind.scripture),
    ];

/// /scripture/:slug/:chapter — the reader.
class ChapterScreen extends ConsumerStatefulWidget {
  const ChapterScreen({super.key, required this.slug, required this.number});
  final String slug;
  final int number;
  @override
  ConsumerState<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends ConsumerState<ChapterScreen> {
  final _seen = <String>{};
  late final ScriptureActions _actions;

  @override
  void initState() {
    super.initState();
    _actions = ref.read(scriptureActionsProvider);
  }

  @override
  void dispose() {
    if (_seen.isNotEmpty) unawaited(_actions.markRead(_seen.toList()).catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final chapter = ref.watch(chapterProvider((widget.slug, widget.number)));
    final title = chapter.value?.textTitle.pick(lang) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text('$title ${l.chapterN(widget.number)}'), actions: [
        if ((chapter.value?.verses ?? const []).any((v) => v.audioUrl != null))
          IconButton(
            tooltip: l.playChapter,
            icon: const Icon(Icons.playlist_play),
            onPressed: () => ref.read(audioHandlerProvider).playTracks(_tracks(chapter.value!.verses, title)),
          ),
      ]),
      body: _async(context, chapter, () => ref.invalidate(chapterProvider((widget.slug, widget.number))), (c) {
        final tracks = _tracks(c.verses, title);
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24, top: 8),
          itemCount: c.verses.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) {
              return ContentWidth(
                child: Column(crossAxisAlignment: .start, children: [
                  if (c.title != null) Text(c.title!.pick(lang), style: Theme.of(context).textTheme.titleLarge),
                  if (c.summary != null) Padding(padding: const EdgeInsets.only(top: 4, bottom: 8), child: Text(c.summary!.pick(lang))),
                ]),
              );
            }
            if (i == c.verses.length + 1) {
              return ContentWidth(
                child: Row(children: [
                  if (widget.number > 1) TextButton.icon(onPressed: () => context.pushReplacement('/scripture/${widget.slug}/${widget.number - 1}'), icon: const Icon(Icons.chevron_left), label: Text(l.chapterN(widget.number - 1))),
                  const Spacer(),
                  TextButton.icon(onPressed: () => context.pushReplacement('/scripture/${widget.slug}/${widget.number + 1}'), icon: const Icon(Icons.chevron_right), label: Text(l.chapterN(widget.number + 1))),
                ]),
              );
            }
            final v = c.verses[i - 1];
            _seen.add(v.id);
            final ti = tracks.indexWhere((t) => t.id == 'verse:${v.id}');
            return ContentWidth(child: VerseCard(verse: v, onPlay: ti < 0 ? null : () => ref.read(audioHandlerProvider).playTracks(tracks, index: ti)));
          },
        );
      }),
    );
  }
}

/// /scripture/bookmarks
class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final texts = {for (final t in ref.watch(textsProvider).value ?? const <ScriptureText>[]) t.id: t};
    return Scaffold(
      appBar: AppBar(title: Text(l.bookmarks)),
      body: _async(context, ref.watch(bookmarksListProvider), () => ref.invalidate(bookmarksListProvider), (rows) {
        if (rows.isEmpty) return Center(child: Text(l.emptyList));
        return ListView.separated(
          itemCount: rows.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (c, i) {
            final b = rows[i];
            final text = texts[b.textId];
            return ContentWidth(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${text?.title.pick(lang) ?? ''} ${b.chapter}.${b.number}'),
                subtitle: Text(b.translation?.pick(lang) ?? b.devanagari, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: text == null ? null : () => context.push('/scripture/${text.slug}/${b.chapter}'),
              ),
            );
          },
        );
      }),
    );
  }
}

/// /scripture/search
class ScriptureSearchScreen extends ConsumerStatefulWidget {
  const ScriptureSearchScreen({super.key});
  @override
  ConsumerState<ScriptureSearchScreen> createState() => _ScriptureSearchScreenState();
}

class _ScriptureSearchScreenState extends ConsumerState<ScriptureSearchScreen> {
  String _q = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final slugs = {for (final t in ref.watch(textsProvider).value ?? const <ScriptureText>[]) t.id: t.slug};
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: InputDecoration(hintText: l.searchHint, border: InputBorder.none),
          textInputAction: TextInputAction.search,
          onChanged: (v) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 350), () => setState(() => _q = v));
          },
          onSubmitted: (v) => setState(() => _q = v),
        ),
      ),
      body: _q.trim().length < 2
          ? const SizedBox.shrink()
          : _async(context, ref.watch(scriptureSearchProvider(_q)), () => ref.invalidate(scriptureSearchProvider(_q)), (hits) {
              if (hits.isEmpty) return Center(child: Text(l.noResults));
              return ListView.builder(
                itemCount: hits.length,
                itemBuilder: (c, i) {
                  final v = hits[i];
                  return ContentWidth(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${v.ref}  ${v.devanagari}', maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(v.translation?.pick(lang) ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                      onTap: slugs[v.textId] == null ? null : () => context.push('/scripture/${slugs[v.textId]}/${v.chapter}'),
                    ),
                  );
                },
              );
            }),
    );
  }
}

/// /scripture/plan/:id — today's reading in a plan.
class PlanReadingScreen extends ConsumerWidget {
  const PlanReadingScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final reading = ref.watch(readingProvider(id));
    final actions = ref.read(scriptureActionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(reading.value?.enrollment.planTitle.pick(lang) ?? l.plans), actions: [
        if (reading.value != null)
          PopupMenuButton<String>(
            onSelected: (v) async {
              final e = reading.value!.enrollment;
              if (v == 'pause') await _run(context, () => actions.setPaused(e.id, !e.paused));
              if (v == 'leave' && context.mounted) {
                await _run(context, () => actions.leave(e.id));
                if (context.mounted) context.pop();
              }
              ref.invalidate(readingProvider(id));
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'pause', child: Text(reading.value!.enrollment.paused ? l.resume : l.pause)),
              PopupMenuItem(value: 'leave', child: Text(l.leavePlan)),
            ],
          ),
      ]),
      body: _async(context, reading, () => ref.invalidate(readingProvider(id)), (r) {
        return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          ContentWidth(
            child: Column(crossAxisAlignment: .stretch, children: [
              Text('${l.dayN(r.day)} / ${r.enrollment.planDays}', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: r.enrollment.progress.clamp(0, 1)),
              for (final p in r.parts) ...[
                if (p.title != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(p.title!.pick(lang), style: Theme.of(context).textTheme.titleSmall)),
                for (final v in p.verses) VerseCard(verse: v),
              ],
              const SizedBox(height: 16),
              if (r.enrollment.todayDone)
                Center(child: Chip(avatar: const Icon(Icons.check), label: Text(l.dayDone)))
              else
                FilledButton.icon(
                  onPressed: () => _run(context, () async {
                    await actions.markRead([for (final p in r.parts) for (final v in p.verses) v.id]);
                    await actions.completeDay(id, r.day);
                  }),
                  icon: const Icon(Icons.check),
                  label: Text(l.markDayDone),
                ),
            ]),
          ),
        ]);
      }),
    );
  }
}
