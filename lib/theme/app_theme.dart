import 'package:flutter/material.dart';

/// A light, modern color scheme seeded from a teal primary.
final ColorScheme _lightScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF006D5B), // teal
  brightness: Brightness.light,
);

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: _lightScheme,
  scaffoldBackgroundColor: _lightScheme.background,

  appBarTheme: AppBarTheme(
    backgroundColor: _lightScheme.primary,
    foregroundColor: _lightScheme.onPrimary,
    elevation: 0,
    centerTitle: true,
  ),

  cardTheme: CardThemeData(
    color: _lightScheme.surface,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _lightScheme.surfaceVariant.withOpacity(0.3),
    hintStyle: TextStyle(color: _lightScheme.onSurface.withOpacity(0.6)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _lightScheme.secondary,
      foregroundColor: _lightScheme.onSecondary,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _lightScheme.secondary,
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
  ),

  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: _lightScheme.secondaryContainer,
    foregroundColor: _lightScheme.onSecondaryContainer,
  ),

  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: _lightScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  ),

  textTheme: Typography.material2021(platform: TargetPlatform.android)
      .black
      .apply(
        bodyColor: _lightScheme.onBackground,
        displayColor: _lightScheme.onBackground,
      ),
);