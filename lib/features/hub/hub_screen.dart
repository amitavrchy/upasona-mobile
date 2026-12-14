import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/shell.dart';
import '../../core/tenant/tenant.dart';
import '../../core/theme/app_theme.dart';
import 'feature_catalog.dart';

typedef HubSection = ({String? title, List<FeatureEntry> entries});

/// A tab that lists features as a responsive grid of tiles; features the organisation turned
/// off are left out (and a section left empty with them).
class HubScreen extends ConsumerWidget {
  const HubScreen({super.key, required this.title, required this.sections, this.footer = const []});
  final String title;
  final List<HubSection> sections;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(featureOnProvider);
    final shown = [
      for (final s in sections) (title: s.title, entries: [for (final e in s.entries) if (on(e.feature)) e]),
    ].where((s) => s.entries.isNotEmpty).toList();
    final cols = switch (context.windowSize) { WindowSize.compact => 2, WindowSize.medium => 3, WindowSize.expanded => 4 };
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [ShellActions()]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (shown.isEmpty && footer.isEmpty)
            Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(context.l10n.emptyList))),
          for (final s in shown)
            ContentWidth(
              maxWidth: 960,
              child: Column(crossAxisAlignment: .stretch, children: [
                if (s.title != null) Padding(padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), child: Text(s.title!, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [for (final e in s.entries) FeatureTile(entry: e)],
                ),
              ]),
            ),
          ...footer,
        ],
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.entry});
  final FeatureEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = entry.label(context.l10n);
    final enabled = entry.route != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (enabled) {
            context.push(entry.route!);
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('$label — ${context.l10n.comingSoon}')));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: .start, mainAxisAlignment: .spaceBetween, children: [
            Icon(entry.icon, color: enabled ? scheme.primary : scheme.outline, size: 32),
            Text(label, style: Theme.of(context).textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}
