import 'package:material_ui/material_ui.dart';

/// Saffron seed shared with the web client's accent colour.
const seedColor = Color(0xFFC2611F);

/// The app's theme; the tenant app passes the organisation's colour as [seed].
ThemeData buildTheme(Brightness brightness, {Color seed = seedColor}) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    appBarTheme: AppBarTheme(centerTitle: false, backgroundColor: scheme.surface, scrolledUnderElevation: 1),
    cardTheme: CardThemeData(elevation: 0, color: scheme.surfaceContainerLow, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(64, 48))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48))),
  );
}

/// Width classes (Material 3 window size classes).
enum WindowSize { compact, medium, expanded }

extension AdaptiveContext on BuildContext {
  WindowSize get windowSize {
    final w = MediaQuery.sizeOf(this).width;
    return w < 600 ? WindowSize.compact : (w < 840 ? WindowSize.medium : WindowSize.expanded);
  }
}

/// Centres content and caps its width on tablets/desktop, with responsive side padding.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final pad = context.windowSize == WindowSize.compact ? 16.0 : 24.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: pad), child: child),
      ),
    );
  }
}
