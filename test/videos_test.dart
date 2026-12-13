import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upasona/features/community/common.dart';
import 'package:upasona/features/videos/videos.dart';
import 'package:url_launcher/url_launcher.dart';

import 'support/test_app.dart';

Map<String, dynamic> vd(String id, String title, {String cat = 'yoga', Map<String, dynamic> extra = const {}}) => {
      'id': id,
      'title': {'en': title},
      'category': cat,
      'durationSeconds': 75,
      'speaker': 'Guru',
      ...extra,
    };

void main() {
  test('duration and playback choice', () {
    expect(videoDuration(75), '1:15');
    expect(videoDuration(3725), '1:02:05');
    expect(videoDuration(null), '');
    expect(Video.fromJson(vd('a', 'A', extra: {'streamUrl': 's', 'embedUrl': 'e'})).playback.kind, 'native');
    expect(Video.fromJson(vd('a', 'A', extra: {'embedUrl': 'e', 'externalUrl': 'x'})).playback, (kind: 'link', src: 'x'));
    expect(Video.fromJson(vd('a', 'A')).playback.kind, 'none');
  });

  testWidgets('list, filter, detail with external link, favorite', (tester) async {
    final opened = <Uri>[];
    final app = await pumpApp(tester,
        overrides: [
          urlOpenerProvider.overrideWithValue((uri, {mode = LaunchMode.platformDefault}) async {
            opened.add(uri);
            return true;
          }),
        ],
        handler: (k) async => switch (k.key) {
              'GET /videos' => (200, {
                  'items': [if (k.query['category'] != 'pranayam') vd('v1', 'Sun salutation'), vd('v2', 'Breath basics', cat: 'pranayam')],
                  'nextCursor': null,
                }),
              'GET /videos/v1' => (200, vd('v1', 'Sun salutation', extra: {
                    'description': {'en': 'Gentle flow'},
                    'embedUrl': 'https://www.youtube.com/embed/x',
                    'externalUrl': 'https://youtu.be/x',
                    'related': [vd('v2', 'Breath basics', cat: 'pranayam')],
                  })),
              'GET /me/videos/favorites' => (200, [vd('v1', 'Sun salutation')]),
              'POST /sync' => (503, {'message': 'offline'}),
              _ => null,
            });
    await app.go(tester, '/videos');
    await tester.pumpAndSettle();
    expect(find.text('Sun salutation'), findsOneWidget);
    await tester.dragUntilVisible(find.widgetWithText(ChoiceChip, 'Pranayam'), find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal), const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pranayam'));
    await tester.pumpAndSettle();
    expect(find.text('Sun salutation'), findsNothing);
    expect(app.adapter.calls.last.queryParameters['category'], 'pranayam');
    await tester.dragUntilVisible(find.widgetWithText(ChoiceChip, 'All'), find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal), const Offset(200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sun salutation'));
    await tester.pumpAndSettle();
    expect(find.text('Gentle flow'), findsOneWidget);
    expect(find.text('Breath basics'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.open_in_new));
    await tester.pump();
    expect(opened.single.toString(), 'https://youtu.be/x');
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Sun salutation'), findsOneWidget);
  });
}
