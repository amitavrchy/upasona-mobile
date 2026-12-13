import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

/// Lets the reader jump the pane to a page.
class PageJumper {
  void Function(int page)? jump;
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

  @override
  void initState() {
    super.initState();
    widget.jumper.jump = _c.jumpToPage;
  }

  @override
  void dispose() {
    widget.jumper.jump = null;
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PdfView(
        controller: _c,
        onPageChanged: widget.onPage,
        onDocumentLoaded: (d) => widget.onLoaded(d.pagesCount),
        backgroundDecoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest),
      );
}
