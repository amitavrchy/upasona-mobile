import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/providers.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Upasona')),
      body: Center(
        child: Column(
          mainAxisSize: .min,
          children: [
            Text('Upasona', style: Theme.of(context).textTheme.headlineMedium),
            if (!config.isProd) Text(config.apiBaseUrl, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
