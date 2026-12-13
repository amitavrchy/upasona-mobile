import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sync/sync_providers.dart';
import 'router.dart';

/// Saffron seed shared with the web client's accent colour.
const seedColor = Color(0xFFC2611F);

class UpasonaApp extends ConsumerWidget {
  const UpasonaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Upasona',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: seedColor)),
      darkTheme: ThemeData(colorScheme: .fromSeed(seedColor: seedColor, brightness: .dark)),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => SyncScheduler(child: child ?? const SizedBox.shrink()),
    );
  }
}
