import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/config/providers.dart';
import '../../core/home_widget/home_widget_sync.dart';
import '../../core/settings/settings.dart';
import '../../core/tenant/tenant.dart';
import '../../core/tenant/tenant_screens.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../daily/daily.dart';
import '../hub/feature_catalog.dart';
import '../hub/hub_screen.dart';
import '../upasona/upasona_status.dart';
import '../upasona/upasona_widgets.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final lang = ref.watch(settingsProvider).languageCode;
    final auth = ref.watch(authProvider);
    final t = Theme.of(context).textTheme;
    final name = auth is SignedIn ? auth.me.name : null;
    final cols = context.windowSize == WindowSize.compact ? 2 : 4;
    final on = ref.watch(featureOnProvider);
    final tenant = ref.watch(tenantProvider);
    final practice = [for (final e in FeatureCatalog.practice) if (on(e.feature)) e];
    ref.watch(homeWidgetSyncProvider);
    return Scaffold(
      appBar: AppBar(title: Text(appTitle(context, ref)), actions: const [ShellActions()]),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        ContentWidth(
          maxWidth: 960,
          child: Column(crossAxisAlignment: .stretch, children: [
            const SizedBox(height: 16),
            if (tenant != null) ...[TenantHeader(tenant: tenant), const SizedBox(height: 12)],
            Text(DateFormat.yMMMMEEEEd(lang).format(DateTime.now()), style: t.titleMedium),
            if (name != null && name.isNotEmpty) Text(name, style: t.headlineSmall),
            if (!config.isProd) Text(config.apiBaseUrl, style: t.bodySmall),
            const SizedBox(height: 16),
            if (on('upasona')) ...[const UpasonaStatusCard(), const SizedBox(height: 8)],
            if (on('daily')) ...[const DailyMantraCard(), const SizedBox(height: 8)],
            if (on('upasona')) const TodaySlots(),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [for (final e in practice) FeatureTile(entry: e)],
            ),
          ]),
        ),
      ]),
    );
  }
}
