import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../core/widgets/brand.dart';

/// Shown for the moment it takes to read the saved sign-in at start-up.
class StartingScreen extends StatelessWidget {
  const StartingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const BrandLogo(size: 112, label: true),
              const SizedBox(height: 20),
              Text(l10n.appName, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 40),
              const OrgMark(),
            ]),
          ),
        ),
      ),
    );
  }
}
