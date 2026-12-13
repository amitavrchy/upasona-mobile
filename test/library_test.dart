import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/library/library_data.dart';
import 'package:upasona/features/library/library_models.dart';
import 'package:upasona/features/library/offline_files.dart';
import 'package:upasona/features/library/pdf_pane.dart';

import 'support/test_app.dart';

Map<String, dynamic> book(String id, String title) => {
      'id': id, 'slug': id, 'title': {'en': title}, 'author': 'Vyasa', 'description': {'en': 'About $title'}, 'categoryId': 'c1', 'tags': [], 'language': 'sa',
      'pageCount': 40, 'fileSize': 2 * 1024 * 1024, 'coverUrl': null, 'license': 'Public domain',
    };

Widget fakePane(Uint8List bytes, int initial, PageJumper jumper, ValueChanged<int> onPage, ValueChanged<int> onLoaded) => _FakePane(bytes, initial, jumper, onLoaded);

class _FakePane extends StatefulWidget {
  const _FakePane(this.bytes, this.initial, this.jumper, this.onLoaded);
  final Uint8List bytes;
  final int initial;
  final PageJumper jumper;
  final ValueChanged<int> onLoaded;
  @override
  State<_FakePane> createState() => _FakePaneState();
}

class _FakePaneState extends State<_FakePane> {
  late int page = widget.initial;
  @override
  void initState() {
    super.initState();
    widget.jumper.jump = (p) => setState(() => page = p);
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onLoaded(40));
  }

  @override
  Widget build(BuildContext context) => Center(child: Text('PDF ${widget.bytes.length}b p$page'));
}

void main() {
  test('helpers', () {
    expect(clampPage(0, 10), 1);
    expect(clampPage(12, 10), 10);
    expect(fileSizeLabel(2 * 1024 * 1024), '2.0 MB');
    expect(fileSizeLabel(2048), '2 KB');
    expect(bookmarksFor([
      {'id': 'a', 'bookId': 'b1', 'page': 9},
      {'id': 'b', 'bookId': 'b1', 'page': 3},
      {'id': 'c', 'bookId': 'b1', 'page': 5, 'deleted': true},
      {'id': 'd', 'bookId': 'b2', 'page': 1},
    ], 'b1').map((r) => r['id']), ['b', 'a']);
  });

  testWidgets('browse → detail → download offline → read: page nav, position, bookmark, search', (tester) async {
    final files = MemoryOfflineFiles();
    var online = true;
    final app = await pumpApp(tester, overrides: [
      offlineFilesProvider.overrideWithValue(files),
      pdfFetcherProvider.overrideWithValue((url, onProgress) async {
        if (!online) throw Exception('offline');
        onProgress?.call(5, 10);
        return Uint8List.fromList(List.filled(url.contains('download') ? 7 : 3, 1));
      }),
      pdfPaneProvider.overrideWithValue(fakePane),
    ], handler: (k) async => switch (k.key) {
          'GET /library/categories' => (200, [
              {'id': 'c1', 'slug': 'gita', 'name': {'en': 'Gita'}, 'description': null, 'books': 2},
            ]),
          'GET /library/books' => (200, {
              'items': k.query['cursor'] == null ? [book('b1', 'Gita Bhashya')] : [book('b2', 'Upanishads')],
              'nextCursor': k.query['cursor'] == null ? 'n1' : null,
            }),
          'GET /library/recent' => (200, []),
          'GET /library/books/b1' => online ? (200, {...book('b1', 'Gita Bhashya'), 'pdfUrl': 'https://s3/b1.pdf', 'downloadUrl': 'https://s3/b1.pdf?download'}) : (503, {'message': 'down'}),
          'GET /library/books/b1/search' => (200, {'query': 'karma', 'results': [{'page': 17, 'snippet': '…karma yoga…'}]}),
          _ => null,
        });
    await app.go(tester, '/library');
    expect(find.text('Gita Bhashya'), findsOneWidget);
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Upanishads'), findsOneWidget);
    await tester.tap(find.text('Gita'));
    await tester.pumpAndSettle();
    expect(app.adapter.calls.last.queryParameters['categoryId'], 'c1');

    await tester.tap(find.text('Gita Bhashya'));
    await tester.pumpAndSettle();
    expect(find.text('40 pages · 2.0 MB'), findsOneWidget);
    await tester.tap(find.text('Download for offline'));
    await tester.pumpAndSettle();
    expect(find.text('Remove download'), findsOneWidget);
    expect(files.files['b1']?.length, 7);

    online = false;
    app.container.invalidate(bookProvider('b1'));
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.text('PDF 7b p1'), findsOneWidget);
    expect(find.text('Page 1 of 40'), findsOneWidget);
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('PDF 7b p2'), findsOneWidget);

    await tester.tap(find.text('Page 2 of 40'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '99');
    await tester.tap(find.widgetWithText(FilledButton, 'Go to page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 40 of 40'), findsOneWidget);

    await tester.tap(find.byTooltip('Add bookmark'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'End');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('End'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    online = true;
    await tester.tap(find.byTooltip('Search in book'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'karma');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('…karma yoga…'));
    await tester.pumpAndSettle();
    expect(find.text('PDF 7b p17'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final ops = <String, List<Map>>{};
    for (final o in app.adapter.calls.where((o) => o.method == 'POST' && o.path == '/sync')) {
      for (final e in ((o.data as Map)['changes'] as Map).entries) {
        (ops[e.key as String] ??= []).addAll([for (final r in e.value as List) r as Map]);
      }
    }
    for (final o in await app.store.outbox()) {
      (ops[o.domain] ??= []).add(o.record);
    }
    expect(ops['library_positions']!.last['page'], 17);
    expect(ops['library_bookmarks']!.single['label'], 'End');
  });
}
