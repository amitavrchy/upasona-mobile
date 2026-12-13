import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/audio/audio_handler.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/settings/settings.dart';
import '../../l10n/app_localizations.dart';
import 'recorder.dart';
import 'sanskrit_data.dart';
import 'sanskrit_models.dart';

String gradeLabel(AppLocalizations l, int g) => switch (g) { 0 => l.grade0, 3 => l.grade3, 4 => l.grade4, _ => l.grade5 };

void playUrl(WidgetRef ref, String url, String title) =>
    ref.read(audioHandlerProvider).playTracks([AudioTrack(id: 'sanskrit:$url', url: url, title: title, kind: AudioSourceKind.other)]);

/// Front → reveal → self-grade (flashcards and SRS review).
class CardFace extends ConsumerStatefulWidget {
  const CardFace({super.key, required this.front, required this.back, this.translit, this.audioUrl, this.grade, required this.onGrade, this.disabled = false});
  final String front, back;
  final String? translit, audioUrl;
  final int? grade;
  final ValueChanged<int> onGrade;
  final bool disabled;
  @override
  ConsumerState<CardFace> createState() => _CardFaceState();
}

class _CardFaceState extends ConsumerState<CardFace> {
  bool _shown = false;
  @override
  void didUpdateWidget(CardFace old) {
    super.didUpdateWidget(old);
    if (old.front != widget.front) _shown = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: .stretch, children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Text(widget.front, style: t.displaySmall, textAlign: TextAlign.center),
            if (widget.translit != null) Text(widget.translit!, style: t.titleMedium?.copyWith(fontStyle: FontStyle.italic)),
            if (widget.audioUrl != null) IconButton(tooltip: l.listenTarget, icon: const Icon(Icons.volume_up), onPressed: () => playUrl(ref, widget.audioUrl!, widget.front)),
            if (_shown) ...[const Divider(height: 32), Text(widget.back, style: t.titleLarge, textAlign: TextAlign.center)],
          ]),
        ),
      ),
      const SizedBox(height: 12),
      if (!_shown)
        FilledButton.tonal(onPressed: () => setState(() => _shown = true), child: Text(l.showAnswer))
      else
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          for (final g in const [0, 3, 4, 5])
            ChoiceChip(label: Text(gradeLabel(l, g)), selected: widget.grade == g, onSelected: widget.disabled ? null : (_) => widget.onGrade(g)),
        ]),
    ]);
  }
}

/// Renders one exercise and reports the learner's input via [onChanged].
class ExerciseView extends ConsumerWidget {
  const ExerciseView({super.key, required this.exercise, required this.value, required this.onChanged, this.onRecording, this.disabled = false});
  final Exercise exercise;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final ValueChanged<String?>? onRecording;
  final bool disabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(settingsProvider).languageCode;
    final t = Theme.of(context).textTheme;
    final ex = exercise;
    final body = switch (ex.type) {
      ExerciseType.mcq => RadioGroup<int>(
          groupValue: value as int?,
          onChanged: (v) => disabled ? null : onChanged(v),
          child: Column(children: [
            for (var i = 0; i < ex.options.length; i++) RadioListTile<int>(value: i, enabled: !disabled, title: Text(ex.options[i].pick(lang))),
          ]),
        ),
      ExerciseType.matching => _Matching(ex: ex, pairs: (value as Map<String, String>?) ?? const {}, onChanged: onChanged, disabled: disabled),
      ExerciseType.fillBlank => _FillBlank(ex: ex, value: (value as List<String>?) ?? List.filled(ex.blanks, ''), onChanged: onChanged, disabled: disabled),
      ExerciseType.flashcard => CardFace(
          front: ex.data['front'] as String? ?? '',
          back: LocalizedTextX.pickOf(ex.data['back'], lang),
          audioUrl: ex.data['audioUrl'] as String?,
          grade: value as int?,
          onGrade: onChanged,
          disabled: disabled,
        ),
      ExerciseType.pronunciation => _Pronunciation(ex: ex, score: value as int?, onScore: onChanged, onRecording: onRecording, disabled: disabled),
    };
    return Column(crossAxisAlignment: .stretch, children: [
      Text(ex.prompt.pick(lang), style: t.titleMedium),
      if (ex.type == ExerciseType.matching) Text(l.matchHint, style: t.bodySmall),
      const SizedBox(height: 12),
      body,
    ]);
  }
}

/// Helper to pick a localized map that may arrive raw in exercise data.
extension LocalizedTextX on Object? {
  static String pickOf(Object? v, String lang) {
    if (v is String) return v;
    if (v is Map) return (v[lang] ?? v['en'] ?? v['bn'] ?? v.values.firstOrNull ?? '') as String;
    return '';
  }
}

class _Matching extends StatefulWidget {
  const _Matching({required this.ex, required this.pairs, required this.onChanged, required this.disabled});
  final Exercise ex;
  final Map<String, String> pairs;
  final ValueChanged<Object?> onChanged;
  final bool disabled;
  @override
  State<_Matching> createState() => _MatchingState();
}

class _MatchingState extends State<_Matching> {
  String? _left;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(crossAxisAlignment: .start, children: [
      Expanded(
        child: Column(children: [
          for (final a in widget.ex.left)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ChoiceChip(
                label: Text(widget.pairs[a] == null ? a : '$a → ${widget.pairs[a]}'),
                selected: _left == a,
                onSelected: widget.disabled ? null : (_) => setState(() => _left = a),
              ),
            ),
        ]),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(children: [
          for (final b in widget.ex.right)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ActionChip(
                label: Text(b),
                backgroundColor: widget.pairs.containsValue(b) ? cs.secondaryContainer : null,
                onPressed: widget.disabled || _left == null
                    ? null
                    : () {
                        widget.onChanged(pairUp(widget.pairs, _left!, b));
                        setState(() => _left = null);
                      },
              ),
            ),
        ]),
      ),
    ]);
  }
}

class _FillBlank extends StatelessWidget {
  const _FillBlank({required this.ex, required this.value, required this.onChanged, required this.disabled});
  final Exercise ex;
  final List<String> value;
  final ValueChanged<Object?> onChanged;
  final bool disabled;
  @override
  Widget build(BuildContext context) {
    final parts = blankParts(ex.text);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 8, children: [
      for (var i = 0; i < parts.length; i++) ...[
        Text(parts[i], style: Theme.of(context).textTheme.titleLarge),
        if (i < parts.length - 1)
          SizedBox(
            width: 120,
            child: TextField(
              key: ValueKey('blank$i'),
              enabled: !disabled,
              onChanged: (v) => onChanged([for (var j = 0; j < ex.blanks; j++) j == i ? v : (j < value.length ? value[j] : '')]),
              decoration: InputDecoration(isDense: true, hintText: '${i + 1}'),
            ),
          ),
      ],
    ]);
  }
}

class _Pronunciation extends ConsumerStatefulWidget {
  const _Pronunciation({required this.ex, required this.score, required this.onScore, required this.onRecording, required this.disabled});
  final Exercise ex;
  final int? score;
  final ValueChanged<Object?> onScore;
  final ValueChanged<String?>? onRecording;
  final bool disabled;
  @override
  ConsumerState<_Pronunciation> createState() => _PronunciationState();
}

class _PronunciationState extends ConsumerState<_Pronunciation> {
  PronunciationRecorder? _rec;
  bool _recording = false;
  bool _recorded = false;
  String? _error;

  @override
  void dispose() {
    _rec?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final l = context.l10n;
    if (!_recording) {
      _rec ??= ref.read(recorderFactoryProvider)();
      final ok = await _rec!.start();
      setState(() {
        _recording = ok;
        _error = ok ? null : l.micDenied;
      });
      return;
    }
    final r = await _rec!.stop();
    setState(() {
      _recording = false;
      _recorded = r != null;
    });
    if (r != null) {
      final key = await ref.read(sanskritApiProvider).uploadRecording(r.bytes, r.contentType);
      widget.onRecording?.call(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final audio = widget.ex.data['audioUrl'] as String?;
    final text = widget.ex.text;
    return Column(crossAxisAlignment: .stretch, children: [
      Text(text, style: t.displaySmall, textAlign: TextAlign.center),
      if (widget.ex.data['transliteration'] != null) Text(widget.ex.data['transliteration'] as String, textAlign: TextAlign.center, style: t.titleMedium),
      const SizedBox(height: 12),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
        if (audio != null) OutlinedButton.icon(onPressed: () => playUrl(ref, audio, text), icon: const Icon(Icons.volume_up), label: Text(l.listenTarget)),
        FilledButton.icon(
          onPressed: widget.disabled ? null : _toggle,
          style: _recording ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error) : null,
          icon: Icon(_recording ? Icons.stop : Icons.mic),
          label: Text(_recording ? l.stopRecording : l.record),
        ),
      ]),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      if (_recorded || widget.score != null) ...[
        const SizedBox(height: 12),
        Text(l.howDidItSound, textAlign: TextAlign.center),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          for (final (s, label) in [(selfScores[0], l.selfGood), (selfScores[1], l.selfClose), (selfScores[2], l.selfPractice)])
            ChoiceChip(label: Text(label), selected: widget.score == s, onSelected: widget.disabled ? null : (_) => widget.onScore(s)),
        ]),
      ],
    ]);
  }
}
