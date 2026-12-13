import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/config/providers.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';

import 'package:go_router/go_router.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final settings = ref.watch(settingsProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          switch (ref.watch(authProvider)) {
            SignedIn() => IconButton(tooltip: l10n.signOut, icon: const Icon(Icons.logout), onPressed: () => ref.read(authProvider.notifier).signOut()),
            SignedOut() => TextButton(onPressed: () => context.push('/sign-in'), child: Text(l10n.signInTitle)),
            AuthUnknown() => const SizedBox.shrink(),
          },
        ],
      ),
      body: ListView(
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                const SizedBox(height: 24),
                Text(l10n.navToday, style: Theme.of(context).textTheme.headlineMedium),
                if (!config.isProd) Text(config.apiBaseUrl, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 24),
                Text(l10n.language, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'bn', label: Text('বাংলা')),
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'hi', label: Text('हिन्दी')),
                  ],
                  selected: {settings.languageCode},
                  onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLanguage(s.first),
                ),
                const SizedBox(height: 16),
                Text(l10n.theme, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                    ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                    ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setThemeMode(s.first),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
