import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cache/media_cache.dart';

/// A network picture that is kept on the phone and shown from there afterwards.
@immutable
class SavedImageProvider extends ImageProvider<SavedImageProvider> {
  const SavedImageProvider(this.url, {required this.cache, required this.fetch});
  final String url;
  final MediaCache cache;
  final MediaFetcher fetch;

  /// The browser keeps pictures itself (and other sites' pictures cannot be read as bytes there).
  static ImageProvider of(WidgetRef ref, String url) =>
      kIsWeb ? NetworkImage(url) : SavedImageProvider(url, cache: ref.watch(mediaCacheProvider), fetch: ref.watch(mediaFetcherProvider));

  @override
  Future<SavedImageProvider> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(SavedImageProvider key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1, debugLabel: url, informationCollector: () => [DiagnosticsProperty<ImageProvider>('Image provider', this)]);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(await loadMedia(cache, fetch, url)));
    } catch (_) {
      // Forget the failure, so the picture is asked for again next time.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is SavedImageProvider && mediaKey(other.url) == mediaKey(url);
  @override
  int get hashCode => mediaKey(url).hashCode;
}

/// `Image.network` that also works without internet once the picture has been seen.
class SavedImage extends ConsumerWidget {
  const SavedImage(this.url, {super.key, this.width, this.height, this.fit, this.semanticLabel, this.excludeFromSemantics = false, required this.errorBuilder});
  final String url;
  final double? width, height;
  final BoxFit? fit;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final ImageErrorWidgetBuilder errorBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Image(
        image: SavedImageProvider.of(ref, url),
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: errorBuilder,
      );
}
