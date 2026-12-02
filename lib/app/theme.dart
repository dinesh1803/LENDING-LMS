import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

/// Design tokens. Emerald seed = money/growth, with generous radii and calm
/// surfaces so figures stay the focus.
class Tokens {
  static const seed = Color(0xFF0B6E4F);
  static const radius = 20.0;
  static const radiusSm = 14.0;
  static const gutter = 16.0;
  static const radiusLg = 28.0;
  static const fast = Duration(milliseconds: 220);
  static const medium = Duration(milliseconds: 320);
}

/// Soft tonal gradient for hero / KPI surfaces, derived from the scheme so it
/// works in light and dark.
LinearGradient tonalGradient(
  ColorScheme s, {
  Color? tint,
  double strength = 1,
}) {
  final c = tint ?? s.primary;
  final dark = s.brightness == Brightness.dark;
  final a = Color.alphaBlend(
    c.withValues(alpha: (dark ? .22 : .16) * strength),
    s.surfaceContainerLow,
  );
  final b = Color.alphaBlend(
    c.withValues(alpha: (dark ? .07 : .04) * strength),
    s.surfaceContainerLowest,
  );
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [a, b],
  );
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Tokens.seed,
    brightness: brightness,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final tt = base.textTheme;
  final textTheme = tt.copyWith(
    headlineMedium: tt.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.5,
    ),
    headlineSmall: tt.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.3,
    ),
    titleLarge: tt.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -.2,
    ),
    titleMedium: tt.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -.1,
    ),
    titleSmall: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    bodyMedium: tt.bodyMedium?.copyWith(height: 1.35),
  );
  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal,
        ),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radius),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: .5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusSm),
        borderSide: BorderSide.none,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const StadiumBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => textTheme.labelMedium?.copyWith(
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: s.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radius),
      ),
    ),
    listTileTheme: const ListTileThemeData(minTileHeight: 56),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radius + 4),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Tokens.radiusSm),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
