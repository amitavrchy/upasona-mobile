import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/bhajan/audio_files.dart';
import 'package:upasona/features/bhajan/bhajan_data.dart';
import 'package:upasona/features/library/library_data.dart';

import 'support/test_app.dart';

Map<String, dynamic> tr(String id, String title, {bool url = false}) => {
      'id': id,
      'slug': id,
      'albumId': 'a1',
      'title': {'en': title},
      'artist': 'Anup',
      'durationSeconds': 125,
      'tags': [],
      if (url) 'downloadUrl': 'https://cdn/$id.mp3',
    };

void main() {
  test('helpers', () {
    expect(fmtDuration(125), '2:05');
    expect(withTrack(['a'], 'b'), ['a', 'b']);
    expect(withTrack(['a', 'b'], 'a'), ['a', 'b']);
  });

  testWidgets('albums → play, favorite, playlist, download and offline play', (tester) async {
    final files = MemoryAudioFiles();
    final app = await pumpApp(
      tester,
      overrides: [
        audioFilesProvider.overrideWithValue(files),
        pdfFetcherProvider.overrideWithValue((url, _) async => Uint8List.fromList([1, 2, 3])),
      ],
      handler: (k) async => switch (k.key) {
        'GET /audio/albums' => (200, [
            {'id': 'a1', 'slug': 'a1', 'title': {'en': 'Evening kirtan'}, 'description': null, 'artist': 'Anup', 'tradition': 'x', 'tags': [], 'tracks': 2, 'coverUrl': null},
          ]),
        'GET /audio/albums/a1' => (200, {'id': 'a1', 'slug': 'a1', 'title': {'en': 'Evening kirtan'}, 'artist': 'Anup', 'tags': [], 'coverUrl': null, 'tracks': [tr('t1', 'Hare Krishna'), tr('t2', 'Govinda')]}),
        'GET /audio/popular' => (200, []),
        'GET /me/audio/recent' => (200, []),
        'POST /audio/offline-manifest' => (200, [for (final id in (k.body as Map)['trackIds'] as List) tr(id as String, id == 't1' ? 'Hare Krishna' : 'Govinda', url: true)]),
        'POST /audio/plays' => (201, {}),
        'POST /sync' => (503, {'message': 'keep outbox'}),
        _ => null,
      },
    );
    await app.go(tester, '/bhajan');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evening kirtan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play all'));
    await tester.pumpAndSettle();
    expect(app.audio.sources.map((s) => s.toString()), ['https://cdn/t1.mp3', 'https://cdn/t2.mp3']);
    expect(app.adapter.calls.where((o) => o.path == '/audio/plays').single.data, {'trackId': 't1', 'seconds': 0});

    await tester.tap(find.byTooltip('Add to favorites').first);
    await tester.pumpAndSettle();
    expect(app.container.read(favoriteIdsProvider), ['t1']);

    await tester.tap(find.byTooltip('More').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Morning');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download for offline'));
    await tester.pumpAndSettle();
    expect(files.files.keys, ['t1']);
    expect(find.byIcon(Icons.offline_pin), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Hare Krishna'));
    await tester.pumpAndSettle();
    expect(app.audio.sources.first.toString(), 'file:///offline/t1.mp3');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Playlists'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Govinda'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Hare Krishna'), findsNothing);
  });
}
