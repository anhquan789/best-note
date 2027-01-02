import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../router/app_page.dart';
import 'app_motion.dart';
import 'tokens.dart';

ThemeData buildTheme(Brightness brightness, {bool highContrast = false}) {
  final light = brightness == Brightness.light;
  final t = highContrast
      ? (light ? AppTokens.lightHighContrast : AppTokens.darkHighContrast)
      : (light ? AppTokens.light : AppTokens.dark);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.primary,
    onPrimary: t.primaryInk,
    primaryContainer: t.primarySoft,
    onPrimaryContainer: t.ink,
    secondary: t.accent,
    onSecondary: t.ink,
    secondaryContainer: t.accentSoft,
    onSecondaryContainer: t.ink,
    error: t.danger,
    onError: t.primaryInk,
    errorContainer: t.dangerSoft,
    onErrorContainer: t.ink,
    surface: t.surface,
    onSurface: t.ink,
    onSurfaceVariant: t.ink2,
    surfaceContainerHighest: t.surface3,
    surfaceContainer: t.surface2,
    outline: t.ink3,
    outlineVariant: t.line,
  );

  // Prototype dùng letter-spacing mặc định (0); Material 3 thêm 0.1–0.5 nên chữ rộng hơn.
  final base = ThemeData(brightness: brightness, useMaterial3: true).textTheme;
  TextStyle? flat(TextStyle? s) => s?.copyWith(letterSpacing: 0);
  final textTheme = base.copyWith(
    displayLarge: flat(base.displayLarge),
    displayMedium: flat(base.displayMedium),
    displaySmall: flat(base.displaySmall),
    headlineLarge: flat(base.headlineLarge),
    headlineMedium: flat(base.headlineMedium),
    headlineSmall: flat(base.headlineSmall),
    titleLarge: flat(base.titleLarge),
    titleMedium: flat(base.titleMedium),
    titleSmall: flat(base.titleSmall),
    bodyLarge: flat(base.bodyLarge),
    bodyMedium: flat(base.bodyMedium),
    bodySmall: flat(base.bodySmall),
    labelLarge: flat(base.labelLarge),
    labelMedium: flat(base.labelMedium),
    labelSmall: flat(base.labelSmall),
  );

  return ThemeData(
    useMaterial3: true,
    textTheme: textTheme,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.bg,
    extensions: [t, AppMotion.standardSet],
    // iOS/macOS: chuyển trang gốc (có vuốt-lùi từ mép trái); nền tảng khác: trượt + mờ theo token AppMotion.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: AppPageTransitionsBuilder(),
      TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
      TargetPlatform.linux: AppPageTransitionsBuilder(),
      TargetPlatform.windows: AppPageTransitionsBuilder(),
    }),
    appBarTheme: AppBarTheme(
      backgroundColor: t.bg,
      foregroundColor: t.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.surface,
      indicatorColor: t.primarySoft,
      height: 64,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: t.primary,
      foregroundColor: t.primaryInk,
      shape: const CircleBorder(),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        side: BorderSide(color: t.line),
      ),
    ),
    // NFR-020: vùng chạm tối thiểu 48dp.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}
