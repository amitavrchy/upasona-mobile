import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/offline.dart';
import 'app/offline_warmup.dart';
import 'core/audio/audio_providers.dart';
import 'core/audio/saved_audio.dart';
import 'core/settings/settings.dart';
import 'core/widgets/vedic.dart';
import 'data/local/open_store.dart';
import 'data/providers.dart';
import 'data/secure_token_store.dart';
import 'data/sync/sync_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (store, prefs, audio) = (await openLocalStore(), await SharedPreferences.getInstance(), await initAudio());
  final offline = await OfflineKit.open();
  runApp(
    ProviderScope(
      observers: [offline.loads],
      retry: offline.retry,
      overrides: [
        localStoreProvider.overrideWithValue(store),
        prefsProvider.overrideWithValue(prefs),
        tokenStoreProvider.overrideWithValue(SecureTokenStore()),
        audioHandlerProvider.overrideWith((ref) => audio..saved = SavedAudio(ref.read)),
        ...offline.overrides,
        offlineWarmupEnabledProvider.overrideWithValue(true),
        openingEnabledProvider.overrideWithValue(true),
      ],
      child: const UpasonaApp(),
    ),
  );
}
