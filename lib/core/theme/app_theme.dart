import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Kesari (saffron) seed shared with the web client's accent colour.
const seedColor = Color(0xFFC2561A);

/// The Vedic palette: sandalwood and parchment by day, deep sandhya maroon by night, with
/// saffron, kumkum and gold. Never plain black and white.
abstract final class Vedic {
  static const saffron = Color(0xFFE07A1F);
  static const kesari = Color(0xFFC2561A);
  static const kumkum = Color(0xFF8C1D18);
  static const gold = Color(0xFFC8962E);
  static const goldLight = Color(0xFFF3D27A);
  static const sandal = Color(0xFFFBF2E2);
  static const night = Color(0xFF1E0F0A);

  /// Practice calendar: tulsi green (both sessions / a full day), haldi yellow (some), sindoor red (none).
  static const tulsi = Color(0xFF3F9B4A);
  static const haldi = Color(0xFFE5B02A);
  static const sindoor = Color(0xFFC4402B);

  /// The dawn glow behind the Om (opening screen, greeting card).
  static const dawn = [Color(0xFFF28C28), Color(0xFFB6421C), Color(0xFF5E120E)];
}

/// Headings in a serif face, which reads closer to a printed scripture than the UI sans.
String? get _serif => switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.linux || TargetPlatform.fuchsia => 'serif',
      TargetPlatform.iOS || TargetPlatform.macOS => 'Georgia',
      TargetPlatform.windows => 'Georgia',
    };

ColorScheme vedicScheme(Brightness brightness, {Color seed = seedColor}) {
  final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  final custom = seed != seedColor;
  if (brightness == Brightness.light) {
    return base.copyWith(
      primary: custom ? base.primary : Vedic.kesari,
      onPrimary: Colors.white,
      primaryContainer: custom ? base.primaryContainer : const Color(0xFFFFDDBF),
      onPrimaryContainer: custom ? base.onPrimaryContainer : const Color(0xFF4A1A00),
      secondary: Vedic.kumkum,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFF7D9CF),
      onSecondaryContainer: const Color(0xFF3F0906),
      tertiary: const Color(0xFF9A6B0C),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFF8E3A8),
      onTertiaryContainer: const Color(0xFF3A2700),
      surface: Vedic.sandal,
      onSurface: const Color(0xFF3A1E10),
      onSurfaceVariant: const Color(0xFF6B4A33),
      surfaceContainerLowest: const Color(0xFFFFFAF1),
      surfaceContainerLow: const Color(0xFFF9EDD8),
      surfaceContainer: const Color(0xFFF5E5C9),
      surfaceContainerHigh: const Color(0xFFF0DCBA),
      surfaceContainerHighest: const Color(0xFFEAD2AB),
      outline: const Color(0xFFB8935C),
      outlineVariant: const Color(0xFFE6CFA6),
    );
  }
  return base.copyWith(
    primary: custom ? base.primary : const Color(0xFFF5A048),
    onPrimary: const Color(0xFF3A1503),
    primaryContainer: custom ? base.primaryContainer : const Color(0xFF6E2D08),
    onPrimaryContainer: custom ? base.onPrimaryContainer : const Color(0xFFFFDDBF),
    secondary: const Color(0xFFEE8A78),
    onSecondary: const Color(0xFF4A0D08),
    secondaryContainer: const Color(0xFF5E1A14),
    onSecondaryContainer: const Color(0xFFFFDAD3),
    tertiary: Vedic.goldLight,
    onTertiary: const Color(0xFF3A2700),
    tertiaryContainer: const Color(0xFF5A4106),
    onTertiaryContainer: const Color(0xFFFCE7B0),
    surface: Vedic.night,
    onSurface: const Color(0xFFF6E6D0),
    onSurfaceVariant: const Color(0xFFD9BE9E),
    surfaceContainerLowest: const Color(0xFF170A06),
    surfaceContainerLow: const Color(0xFF26140D),
    surfaceContainer: const Color(0xFF2D1910),
    surfaceContainerHigh: const Color(0xFF372016),
    surfaceContainerHighest: const Color(0xFF42281C),
    outline: const Color(0xFF8E6C48),
    outlineVariant: const Color(0xFF4F3524),
  );
}

/// The app's theme; the tenant app passes the organisation's colour as [seed] (it becomes the
/// primary colour; the sandalwood and sandhya surfaces stay).
ThemeData buildTheme(Brightness brightness, {Color seed = seedColor}) {
  final scheme = vedicScheme(brightness, seed: seed);
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  final serif = _serif;
  TextStyle? heading(TextStyle? s) => s?.copyWith(fontFamily: serif, fontWeight: FontWeight.w600, color: scheme.onSurface);
  final text = base.textTheme.copyWith(
    displaySmall: heading(base.textTheme.displaySmall),
    headlineLarge: heading(base.textTheme.headlineLarge),
    headlineMedium: heading(base.textTheme.headlineMedium),
    headlineSmall: heading(base.textTheme.headlineSmall),
    titleLarge: heading(base.textTheme.titleLarge),
    titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: scheme.outlineVariant));
  return ThemeData(
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      scrolledUnderElevation: 1,
      surfaceTintColor: scheme.primary,
      titleTextStyle: text.titleLarge?.copyWith(color: brightness == Brightness.light ? Vedic.kumkum : Vedic.goldLight),
    ),
    cardTheme: CardThemeData(elevation: 0, color: scheme.surfaceContainerLowest, shape: shape, margin: const EdgeInsets.symmetric(vertical: 4)),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.primary.withValues(alpha: 0.18),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium?.copyWith(letterSpacing: 0, color: s.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : null),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(backgroundColor: scheme.surfaceContainerLow, indicatorColor: scheme.primary.withValues(alpha: 0.18), selectedIconTheme: IconThemeData(color: scheme.primary)),
    chipTheme: ChipThemeData(side: BorderSide(color: scheme.outlineVariant), backgroundColor: scheme.surfaceContainerLowest, selectedColor: scheme.primary.withValues(alpha: 0.18)),
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      enabledBorder: OutlineInputBorder(borderRadius: const BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: scheme.outline)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48), side: BorderSide(color: scheme.outline), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    ),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: brightness == Brightness.light ? const Color(0xFF4A1C10) : const Color(0xFFF3DDB8)),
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
  const ContentWidth({super.key, required this.child, this.maxWidth = 720, this.heightFactor});
  final Widget child;
  final double maxWidth;

  /// 1 keeps it as tall as its child where the height is bounded (a bottom bar).
  final double? heightFactor;

  @override
  Widget build(BuildContext context) {
    final pad = context.windowSize == WindowSize.compact ? 16.0 : 24.0;
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: pad), child: child),
      ),
    );
  }
}
