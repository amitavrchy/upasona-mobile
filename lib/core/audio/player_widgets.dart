import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../theme/app_theme.dart';
import 'audio_handler.dart';
import 'audio_providers.dart';

String formatDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes.remainder(60), s = d.inSeconds.remainder(60);
  final mm = m.toString().padLeft(h > 0 ? 2 : 1, '0'), ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

/// Compact bar above the navigation while something is loaded; tap opens the full player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(nowPlayingProvider).value;
    if (item == null) return const SizedBox.shrink();
    final state = ref.watch(playbackStateProvider).value;
    final pos = ref.watch(positionProvider).value ?? Duration.zero;
    final h = ref.read(audioHandlerProvider);
    final l10n = context.l10n;
    final playing = state?.playing ?? false;
    final total = item.duration?.inMilliseconds ?? 0;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: InkWell(
        onTap: () => context.push('/player'),
        child: Column(mainAxisSize: .min, children: [
          LinearProgressIndicator(value: total > 0 ? (pos.inMilliseconds / total).clamp(0, 1) : 0, minHeight: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(children: [
              const Icon(Icons.music_note),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: .start, mainAxisSize: .min, children: [
                  Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                  if (item.artist != null) Text(item.artist!, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              IconButton(tooltip: playing ? l10n.pause : l10n.play, icon: Icon(playing ? Icons.pause : Icons.play_arrow), onPressed: playing ? h.pause : h.play),
              IconButton(tooltip: l10n.stop, icon: const Icon(Icons.close), onPressed: h.stop),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Full-screen player: seek bar, transport controls, speed, queue.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  static const speeds = [0.75, 1.0, 1.25, 1.5];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final item = ref.watch(nowPlayingProvider).value;
    final state = ref.watch(playbackStateProvider).value;
    final pos = ref.watch(positionProvider).value ?? Duration.zero;
    final h = ref.read(audioHandlerProvider);
    final queue = h.queue.value;
    final t = Theme.of(context).textTheme;
    final playing = state?.playing ?? false;
    final total = item?.duration ?? Duration.zero;
    final loading = state?.processingState == AudioProcessingState.loading || state?.processingState == AudioProcessingState.buffering;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.nowPlaying)),
      body: item == null
          ? Center(child: Text(l10n.emptyList))
          : ListView(padding: const EdgeInsets.symmetric(vertical: 24), children: [
              ContentWidth(
                maxWidth: 560,
                child: Column(crossAxisAlignment: .stretch, children: [
                  Icon(Icons.album, size: 160, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 24),
                  Text(item.title, style: t.headlineSmall, textAlign: TextAlign.center),
                  if (item.artist != null) Text(item.artist!, style: t.bodyLarge, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Slider(
                    value: total.inMilliseconds > 0 ? pos.inMilliseconds.clamp(0, total.inMilliseconds).toDouble() : 0,
                    max: total.inMilliseconds > 0 ? total.inMilliseconds.toDouble() : 1,
                    onChanged: total.inMilliseconds > 0 ? (v) => h.seek(Duration(milliseconds: v.round())) : null,
                    semanticFormatterCallback: (v) => formatDuration(Duration(milliseconds: v.round())),
                  ),
                  Row(mainAxisAlignment: .spaceBetween, children: [Text(formatDuration(pos)), Text(formatDuration(total))]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: .center, children: [
                    IconButton(iconSize: 36, tooltip: l10n.previous, icon: const Icon(Icons.skip_previous), onPressed: h.skipToPrevious),
                    const SizedBox(width: 12),
                    loading
                        ? const SizedBox.square(dimension: 64, child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                        : IconButton.filled(iconSize: 48, tooltip: playing ? l10n.pause : l10n.play, icon: Icon(playing ? Icons.pause : Icons.play_arrow), onPressed: playing ? h.pause : h.play),
                    const SizedBox(width: 12),
                    IconButton(iconSize: 36, tooltip: l10n.trackNext, icon: const Icon(Icons.skip_next), onPressed: h.skipToNext),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 4, children: [
                    Text('${l10n.speed}:'),
                    for (final s in speeds) ChoiceChip(label: Text('${s}x'), selected: (state?.speed ?? 1) == s, onSelected: (_) => h.setSpeed(s)),
                  ]),
                  const SizedBox(height: 8),
                  SleepTimerButton(handler: h),
                  if (queue.length > 1) ...[
                    const SizedBox(height: 16),
                    for (var i = 0; i < queue.length; i++)
                      ListTile(
                        selected: state?.queueIndex == i,
                        leading: Icon(state?.queueIndex == i ? Icons.graphic_eq : Icons.music_note_outlined),
                        title: Text(queue[i].title),
                        subtitle: queue[i].artist == null ? null : Text(queue[i].artist!),
                        onTap: () => h.skipToQueueItem(i),
                      ),
                  ],
                ]),
              ),
            ]),
    );
  }
}

/// Sleep timer: pick 5–60 minutes or the end of the track; shows what's set and lets you cancel.
class SleepTimerButton extends StatelessWidget {
  const SleepTimerButton({super.key, required this.handler});
  final UpasonaAudioHandler handler;

  static const minutes = [5, 10, 15, 30, 45, 60];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<SleepTimer?>(
      valueListenable: handler.sleepTimer,
      builder: (context, timer, _) {
        final label = switch (timer) {
          null => l.sleepTimer,
          SleepTimer(endOfTrack: true) => l.sleepEndOfTrack,
          SleepTimer(:final at?) => l.sleepUntil(TimeOfDay.fromDateTime(at).format(context)),
          _ => l.sleepTimer,
        };
        return Center(
          child: OutlinedButton.icon(
            key: const Key('sleep-timer'),
            icon: Icon(timer == null ? Icons.bedtime_outlined : Icons.bedtime),
            label: Text(label),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (ctx) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
                  for (final m in minutes)
                    ListTile(
                      title: Text(l.minutesCount(m)),
                      onTap: () {
                        handler.setSleepTimer(Duration(minutes: m));
                        Navigator.pop(ctx);
                      },
                    ),
                  ListTile(
                    title: Text(l.sleepEndOfTrack),
                    onTap: () {
                      handler.setSleepTimer(null, endOfTrack: true);
                      Navigator.pop(ctx);
                    },
                  ),
                  if (timer != null)
                    ListTile(
                      leading: const Icon(Icons.close),
                      title: Text(l.sleepOff),
                      onTap: () {
                        handler.setSleepTimer(null);
                        Navigator.pop(ctx);
                      },
                    ),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}
