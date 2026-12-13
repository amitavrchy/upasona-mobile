import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/local/open_store.dart';
import 'data/sync/sync_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await openLocalStore();
  runApp(ProviderScope(overrides: [localStoreProvider.overrideWithValue(store)], child: const UpasonaApp()));
}
