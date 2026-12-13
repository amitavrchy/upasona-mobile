import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/settings/settings.dart';
import '../../core/widgets/error_text.dart';
import '../../data/api_exception.dart';
import '../../data/models/localized.dart';
import '../auth/auth_controller.dart';
import 'kids_data.dart';

Widget _retry(BuildContext context, Object e, VoidCallback f) => Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(errorMessage(context, e), textAlign: TextAlign.center),
          TextButton(onPressed: f, child: Text(context.l10n.retry)),
        ]),
      ),
    );

const _spinner = Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));

/// Counts kids screen time (every 15 s while the app is in the foreground).
mixin _KidsClock<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  static const tick = 15;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    final time = ref.read(kidsTimeProvider.notifier);
    _clock = Timer.periodic(const Duration(seconds: tick), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) time.add(tick);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }
}

class _TimeUp extends StatelessWidget {
  const _TimeUp();
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const ExcludeSemantics(child: Text('🌙', style: TextStyle(fontSize: 48))),
            Text(l.kidsTimeUp, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l.kidsTimeUpHelp, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: () => context.push('/kids/parents'), child: Text(l.kidsParents)),
          ]),
        ),
      ),
    );
  }
}

class KidsScreen extends ConsumerStatefulWidget {
  const KidsScreen({super.key});
  @override
  ConsumerState<KidsScreen> createState() => _KidsScreenState();
}

class _KidsScreenState extends ConsumerState<KidsScreen> with _KidsClock {
  int? _age;
  bool _ageTouched = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final kidMode = ref.watch(kidModeProvider);
    final age = _ageTouched ? _age : ref.watch(kidsSettingsProvider).value?.childAge;
    final left = ref.watch(kidsMinutesLeftProvider);
    final stories = ref.watch(kidsStoriesProvider(age));
    final progress = ref.watch(kidsProgressProvider).value ?? const {};
    final t = Theme.of(context).textTheme;
    return PopScope(
      canPop: !kidMode,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !kidMode,
          title: Text(l.kidsTitle),
          actions: [IconButton(tooltip: l.kidsParents, icon: const Icon(Icons.lock_outline), onPressed: () => context.push('/kids/parents'))],
        ),
        body: left == 0
            ? const _TimeUp()
            : ListView(padding: const EdgeInsets.all(12), children: [
                Text(l.kidsSubtitle, style: t.bodyLarge),
                if (left != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('⏳ ${l.kidsTimeLeft(left)}', style: t.bodySmall)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, children: [
                  ChoiceChip(label: Text(l.festivalsAll), selected: age == null, onSelected: (_) => setState(() {
                    _ageTouched = true;
                    _age = null;
                  })),
                  for (var a = 3; a <= 12; a++) ChoiceChip(label: Text(l.kidsAgeN(a)), selected: age == a, onSelected: (_) => setState(() {
                    _ageTouched = true;
                    _age = a;
                  })),
                ]),
                const SizedBox(height: 8),
                switch (stories) {
                  AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.all(24), child: Text(l.kidsEmpty, textAlign: TextAlign.center)),
                  AsyncData(:final value) => LayoutBuilder(
                      builder: (context, c) => GridView.count(
                        crossAxisCount: c.maxWidth > 700 ? 3 : 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 0.72,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        children: [for (final s in value) _StoryCard(s, lang: lang, done: progress[s.id]?.completed ?? false)],
                      ),
                    ),
                  AsyncError(:final error) => _retry(context, error, () => ref.invalidate(kidsStoriesProvider(age))),
                  _ => _spinner,
                },
              ]),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard(this.s, {required this.lang, required this.done});
  final StorySummary s;
  final String lang;
  final bool done;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final fallback = Container(color: cs.tertiaryContainer, child: Icon(Icons.auto_stories, size: 48, color: cs.onTertiaryContainer));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/kids/story/${s.id}'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              s.coverUrl == null ? fallback : Image.network(s.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
              if (done) Positioned(top: 6, right: 6, child: CircleAvatar(radius: 14, backgroundColor: cs.primary, child: Icon(Icons.check, size: 18, color: cs.onPrimary, semanticLabel: l.kidsDone))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title.pick(lang), style: t.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              Text([l.kidsAge(s.ageMin, s.ageMax), if (s.readingMinutes != null) l.kidsReadMinutes(s.readingMinutes!)].join(' · '), style: t.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A picture story page by page, narration, then the lesson and a little quiz.
class KidsStoryScreen extends ConsumerStatefulWidget {
  const KidsStoryScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<KidsStoryScreen> createState() => _KidsStoryScreenState();
}

class _KidsStoryScreenState extends ConsumerState<KidsStoryScreen> with _KidsClock {
  final _pager = PageController();
  int _page = 0;
  bool _end = false;
  bool _restored = false;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _go(Story s, int p) {
    setState(() => _page = p);
    _pager.animateToPage(p, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    ref.read(kidsActionsProvider).progress(widget.id, p, false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final res = ref.watch(kidsStoryProvider(widget.id));
    final left = ref.watch(kidsMinutesLeftProvider);
    final s = res.value;
    if (s != null && !_restored) {
      _restored = true;
      final p = ref.read(kidsProgressProvider).value?[widget.id];
      if (p != null && !p.completed && p.lastPage > 0 && p.lastPage < s.pages.length) {
        _page = p.lastPage;
        WidgetsBinding.instance.addPostFrameCallback((_) => _pager.hasClients ? _pager.jumpToPage(_page) : null);
      }
    }
    final narration = s?.narration(lang);
    return Scaffold(
      appBar: AppBar(title: Text(s?.summary.title.pick(lang) ?? l.kidsTitle), actions: [
        if (narration != null && !_end)
          IconButton(
            tooltip: l.kidsListen,
            icon: const Icon(Icons.volume_up),
            onPressed: () => ref.read(audioHandlerProvider).playTracks([AudioTrack(id: 'kids:${s!.summary.id}', url: narration, title: s.summary.title.pick(lang))]),
          ),
      ]),
      body: left == 0
          ? const _TimeUp()
          : switch (res) {
              AsyncData(value: final s) when _end => _StoryEnd(story: s, onBack: () => setState(() => _end = false)),
              AsyncData(value: final s) when s.pages.isEmpty => Center(child: Text(l.emptyList)),
              AsyncData(value: final s) => Column(children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pager,
                      itemCount: s.pages.length,
                      onPageChanged: (p) {
                        setState(() => _page = p);
                        ref.read(kidsActionsProvider).progress(widget.id, p, false);
                      },
                      itemBuilder: (_, i) => _PageView(page: s.pages[i], lang: lang),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        IconButton.filledTonal(tooltip: l.previous, iconSize: 32, icon: const Icon(Icons.arrow_back), onPressed: _page == 0 ? null : () => _go(s, _page - 1)),
                        Expanded(child: Text(l.kidsPageOf(_page + 1, s.pages.length), textAlign: TextAlign.center)),
                        _page >= s.pages.length - 1
                            ? FilledButton.icon(
                                icon: const Icon(Icons.check),
                                label: Text(l.kidsDone),
                                onPressed: () {
                                  ref.read(kidsActionsProvider).progress(widget.id, _page, true);
                                  ref.invalidate(kidsProgressProvider);
                                  setState(() => _end = true);
                                },
                              )
                            : IconButton.filled(tooltip: l.next, iconSize: 32, icon: const Icon(Icons.arrow_forward), onPressed: () => _go(s, _page + 1)),
                      ]),
                    ),
                  ),
                ]),
              AsyncError(:final error) => _retry(context, error, () => ref.invalidate(kidsStoryProvider(widget.id))),
              _ => _spinner,
            },
    );
  }
}

class _PageView extends StatelessWidget {
  const _PageView({required this.page, required this.lang});
  final ({LocalizedText text, String? imageUrl}) page;
  final String lang;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (page.imageUrl != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(aspectRatio: 4 / 3, child: Image.network(page.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
        ),
      const SizedBox(height: 16),
      Text(page.text.pick(lang), style: t.headlineSmall?.copyWith(height: 1.5)),
    ]);
  }
}

class _StoryEnd extends ConsumerStatefulWidget {
  const _StoryEnd({required this.story, required this.onBack});
  final Story story;
  final VoidCallback onBack;
  @override
  ConsumerState<_StoryEnd> createState() => _StoryEndState();
}

class _StoryEndState extends ConsumerState<_StoryEnd> {
  final _answers = <int, int>{};
  ({int score, int total, List<({bool correct, int correctIndex})> results, LocalizedText? moral})? _result;
  bool _busy = false;

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      final r = await ref.read(kidsActionsProvider).submitQuiz(widget.story.summary.id, [for (final q in widget.story.quiz) _answers[q.index] ?? 0]);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final s = widget.story;
    final r = _result;
    final moral = r?.moral ?? s.moral;
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (moral != null)
        Card(
          color: cs.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('🌼 ${l.kidsMoral}', style: t.titleMedium),
              const SizedBox(height: 8),
              Text(moral.pick(lang), style: t.bodyLarge),
            ]),
          ),
        ),
      if (s.quiz.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text('🧩 ${l.kidsQuiz}', style: t.titleLarge),
        for (final (i, q) in s.quiz.indexed) ...[
          const SizedBox(height: 12),
          Text(q.prompt.pick(lang), style: t.titleMedium),
          RadioGroup<int>(
            groupValue: _answers[q.index],
            onChanged: (v) => r != null || v == null ? null : setState(() => _answers[q.index] = v),
            child: Column(children: [
              for (var o = 0; o < q.options.length; o++)
                RadioListTile<int>(
                  value: o,
                  enabled: r == null,
                  title: Text(q.options[o].pick(lang)),
                  secondary: r == null || i >= r.results.length
                      ? null
                      : (o == r.results[i].correctIndex
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : (_answers[q.index] == o ? Icon(Icons.cancel, color: cs.error) : null)),
                ),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        if (r != null)
          Semantics(liveRegion: true, child: Text(l.kidsScore(r.score, r.total), style: t.headlineSmall, textAlign: TextAlign.center))
        else
          FilledButton(onPressed: _busy || _answers.length < s.quiz.length ? null : _check, child: Text(l.kidsCheck)),
      ],
      const SizedBox(height: 16),
      OverflowBar(alignment: MainAxisAlignment.spaceBetween, overflowAlignment: OverflowBarAlignment.end, children: [
        TextButton(onPressed: widget.onBack, child: Text('← ${l.kidsBackToStory}')),
        FilledButton.tonal(onPressed: () => context.go('/kids'), child: Text(l.kidsMoreStories)),
      ]),
      if (s.attribution != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(s.attribution!, style: t.bodySmall)),
    ]);
  }
}

/// Parental gate, then kid mode and (signed in) PIN, child age and daily limit.
class KidsParentsScreen extends ConsumerStatefulWidget {
  const KidsParentsScreen({super.key});
  @override
  ConsumerState<KidsParentsScreen> createState() => _KidsParentsScreenState();
}

class _KidsParentsScreenState extends ConsumerState<KidsParentsScreen> {
  GatePass? _pass;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final signedIn = ref.watch(authProvider) is SignedIn;
    final settings = ref.watch(kidsSettingsProvider);
    final open = passValid(_pass);
    return Scaffold(
      appBar: AppBar(title: Text(open ? l.kidsSettings : l.kidsGate)),
      body: !open
          ? (signedIn && settings.isLoading
              ? _spinner
              : (signedIn && (settings.value?.hasPin ?? false) ? _PinGate(onPass: (p) => setState(() => _pass = p)) : _ChallengeGate(onPass: (p) => setState(() => _pass = p))))
          : _ParentPanel(pass: _pass!, settings: settings.value, signedIn: signedIn, onExpired: () => setState(() => _pass = null)),
    );
  }
}

class _ChallengeGate extends ConsumerStatefulWidget {
  const _ChallengeGate({required this.onPass});
  final ValueChanged<GatePass> onPass;
  @override
  ConsumerState<_ChallengeGate> createState() => _ChallengeGateState();
}

class _ChallengeGateState extends ConsumerState<_ChallengeGate> {
  late Future<({String challengeId, LocalizedText question})> _c = ref.read(kidsActionsProvider).challenge();
  final _answer = TextEditingController();
  bool _wrong = false, _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit(String id) async {
    final v = int.tryParse(_answer.text.trim());
    if (v == null) return;
    setState(() => _busy = true);
    try {
      widget.onPass(await ref.read(kidsActionsProvider).verifyChallenge(id, v));
    } catch (_) {
      _answer.clear();
      if (mounted) {
        setState(() {
          _wrong = true;
          _c = ref.read(kidsActionsProvider).challenge();
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    return FutureBuilder(
      future: _c,
      builder: (context, snap) {
        if (snap.hasError) return _retry(context, snap.error!, () => setState(() => _c = ref.read(kidsActionsProvider).challenge()));
        final c = snap.data;
        if (c == null) return _spinner;
        return ListView(padding: const EdgeInsets.all(24), children: [
          Text(l.kidsGateHelp),
          const SizedBox(height: 12),
          Text(c.question.pick(lang), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          TextField(
            controller: _answer,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d-]'))],
            decoration: InputDecoration(labelText: l.kidsAnswer, border: const OutlineInputBorder()),
            onSubmitted: (_) => _submit(c.challengeId),
          ),
          if (_wrong) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.kidsWrongAnswer, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 12),
          FilledButton(onPressed: _busy ? null : () => _submit(c.challengeId), child: Text(l.submit)),
        ]);
      },
    );
  }
}

class _PinGate extends ConsumerStatefulWidget {
  const _PinGate({required this.onPass});
  final ValueChanged<GatePass> onPass;
  @override
  ConsumerState<_PinGate> createState() => _PinGateState();
}

class _PinGateState extends ConsumerState<_PinGate> {
  final _pin = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!RegExp(r'^\d{4,6}$').hasMatch(_pin.text)) return;
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      widget.onPass(await ref.read(kidsActionsProvider).verifyPin(_pin.text));
    } on ApiException catch (e) {
      _pin.clear();
      final left = e.details is Map ? ((e.details as Map)['attemptsLeft'] as num?)?.toInt() : null;
      setState(() => _error = e.statusCode == 429 || left == 0 ? l.kidsPinLocked : (left != null ? l.kidsWrongPin(left) : e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(padding: const EdgeInsets.all(24), children: [
      TextField(
        controller: _pin,
        obscureText: true,
        maxLength: 6,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: l.kidsPin, border: const OutlineInputBorder()),
        onSubmitted: (_) => _submit(),
      ),
      if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      const SizedBox(height: 12),
      FilledButton(onPressed: _busy ? null : _submit, child: Text(l.submit)),
    ]);
  }
}

class _ParentPanel extends ConsumerStatefulWidget {
  const _ParentPanel({required this.pass, required this.settings, required this.signedIn, required this.onExpired});
  final GatePass pass;
  final KidsSettings? settings;
  final bool signedIn;
  final VoidCallback onExpired;
  @override
  ConsumerState<_ParentPanel> createState() => _ParentPanelState();
}

class _ParentPanelState extends ConsumerState<_ParentPanel> {
  late int? _age = widget.settings?.childAge;
  late int? _limit = widget.settings?.dailyLimitMinutes;
  final _pin = TextEditingController();
  bool _clearPin = false, _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!passValid(widget.pass)) return widget.onExpired();
    if (_pin.text.isNotEmpty && !RegExp(r'^\d{4,6}$').hasMatch(_pin.text)) {
      messenger.showSnackBar(SnackBar(content: Text(l.kidsPinRule)));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(kidsActionsProvider).saveSettings(widget.pass, childAge: _age, dailyLimitMinutes: _limit, pin: _clearPin ? '' : (_pin.text.isEmpty ? null : _pin.text));
      messenger.showSnackBar(SnackBar(content: Text(l.saved)));
      if (mounted) widget.onExpired(); // a pass is good for one change
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kidMode = ref.watch(kidModeProvider);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.kidsKidMode, style: t.titleMedium),
      Text(l.kidsKidModeHelp, style: t.bodySmall),
      const SizedBox(height: 8),
      kidMode
          ? OutlinedButton.icon(
              icon: const Icon(Icons.lock_open),
              label: Text(l.kidsExitKidMode),
              onPressed: () async {
                await ref.read(kidModeProvider.notifier).set(false);
                if (context.mounted) context.go('/');
              },
            )
          : FilledButton.icon(
              icon: const Icon(Icons.child_care),
              label: Text(l.kidsStartKidMode),
              onPressed: () async {
                await ref.read(kidModeProvider.notifier).set(true);
                if (context.mounted) context.go('/kids');
              },
            ),
      const Divider(height: 32),
      if (!widget.signedIn)
        Text(l.kidsSignInForSettings)
      else ...[
        DropdownButtonFormField<int?>(
          initialValue: _age,
          decoration: InputDecoration(labelText: l.kidsChildAge),
          items: [DropdownMenuItem(value: null, child: Text(l.festivalsAll)), for (var a = 3; a <= 12; a++) DropdownMenuItem(value: a, child: Text(l.kidsAgeN(a)))],
          onChanged: (v) => setState(() => _age = v),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int?>(
          initialValue: _limit,
          decoration: InputDecoration(labelText: l.kidsDailyLimit),
          items: [DropdownMenuItem(value: null, child: Text(l.kidsNoLimit)), for (final m in const [15, 30, 45, 60, 90, 120]) DropdownMenuItem(value: m, child: Text('$m'))],
          onChanged: (v) => setState(() => _limit = v),
        ),
        const SizedBox(height: 16),
        Text(widget.settings?.hasPin ?? false ? l.kidsPinSet : l.kidsPinHelp, style: t.bodySmall),
        TextField(
          controller: _pin,
          enabled: !_clearPin,
          obscureText: true,
          maxLength: 6,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: widget.settings?.hasPin ?? false ? l.kidsChangePin : l.kidsSetPin, helperText: l.kidsPinRule),
        ),
        if (widget.settings?.hasPin ?? false)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.kidsRemovePin),
            subtitle: _clearPin ? Text(l.kidsPinWillClear) : null,
            value: _clearPin,
            onChanged: (v) => setState(() => _clearPin = v ?? false),
          ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
      ],
    ]);
  }
}
