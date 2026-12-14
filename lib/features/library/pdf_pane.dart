import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

/// Lets the reader drive the pane: jump to a page, set the zoom (1 = fit page).
class PageJumper {
  void Function(int page)? jump;
  void Function(double zoom)? zoom;
}

typedef PdfPaneBuilder = Widget Function(Uint8List bytes, int initialPage, PageJumper jumper, ValueChanged<int> onPage, ValueChanged<int> onLoaded);

/// The PDF surface; overridable in tests (platform renderer isn't available there).
final pdfPaneProvider = Provider<PdfPaneBuilder>(
  (ref) => (bytes, initialPage, jumper, onPage, onLoaded) => _PdfxPane(bytes: bytes, initialPage: initialPage, jumper: jumper, onPage: onPage, onLoaded: onLoaded),
);

class _PdfxPane extends StatefulWidget {
  const _PdfxPane({required this.bytes, required this.initialPage, required this.jumper, required this.onPage, required this.onLoaded});
  final Uint8List bytes;
  final int initialPage;
  final PageJumper jumper;
  final ValueChanged<int> onPage, onLoaded;
  @override
  State<_PdfxPane> createState() => _PdfxPaneState();
}

class _PdfxPaneState extends State<_PdfxPane> {
  late final PdfController _c = PdfController(document: PdfDocument.openData(widget.bytes), initialPage: widget.initialPage);
  final _pages = <int, PhotoViewController>{};
  double _zoom = 1;

  @override
  void initState() {
    super.initState();
    widget.jumper
      ..jump = _c.jumpToPage
      ..zoom = _setZoom;
  }

  @override
  void dispose() {
    widget.jumper
      ..jump = null
      ..zoom = null;
    for (final c in _pages.values) {
      c.dispose();
    }
    _c.dispose();
    super.dispose();
  }

  /// Scales pages already on screen by the change (keeping any pinch on top of it);
  /// pages built later start at the new zoom.
  void _setZoom(double zoom) {
    final ratio = zoom / _zoom;
    _zoom = zoom;
    for (final c in _pages.values) {
      final s = c.scale;
      if (s != null) c.scale = s * ratio;
    }
  }

  PhotoViewGalleryPageOptions _page(BuildContext context, Future<PdfPageImage> image, int index, PdfDocument document) => PhotoViewGalleryPageOptions(
        imageProvider: PdfPageImageProvider(image, index, document.id),
        controller: _pages.putIfAbsent(index, PhotoViewController.new),
        minScale: PhotoViewComputedScale.contained * 1,
        maxScale: PhotoViewComputedScale.contained * 4,
        initialScale: PhotoViewComputedScale.contained * _zoom,
        heroAttributes: PhotoViewHeroAttributes(tag: '${document.id}-$index'),
      );

  @override
  Widget build(BuildContext context) => PdfView(
        controller: _c,
        onPageChanged: widget.onPage,
        onDocumentLoaded: (d) => widget.onLoaded(d.pagesCount),
        builders: PdfViewBuilders<DefaultBuilderOptions>(options: const DefaultBuilderOptions(), pageBuilder: _page),
        backgroundDecoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest),
      );
}
