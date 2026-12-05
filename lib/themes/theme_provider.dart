import 'dart:convert';

import 'package:aiphotokit/data/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.accent, required this.card});

  final Color accent;
  final Color card;

  @override
  AppColors copyWith({Color? accent, Color? card}) =>
      AppColors(accent: accent ?? this.accent, card: card ?? this.card);

  @override
  AppColors lerp(covariant AppColors? other, double t) =>
      other == null
          ? this
          : AppColors(
            accent: Color.lerp(accent, other.accent, t)!,
            card: Color.lerp(card, other.card, t)!,
          );
}

class ThemeProvider extends ChangeNotifier {
  ThemeProvider.fromJson(Map<String, dynamic> json, {DateTime? today})
    : themes = List.unmodifiable(
        (json['themes'] as List).map(
          (item) => ThemeModel.fromJson(item as Map<String, dynamic>),
        ),
      ),
      defaultPalette = _readDefaultPalette(json),
      _today = today,
      _configuredThemeId = json['activeTheme'] as String? {
    if (themes.isEmpty) throw const FormatException('No themes configured');
    final ids = themes.map((theme) => theme.id).toSet();
    if (ids.length != themes.length ||
        (_configuredThemeId != null && !ids.contains(_configuredThemeId))) {
      throw const FormatException('Invalid or duplicate theme ID');
    }
    for (final theme in themes) {
      if (theme.styles.isEmpty || theme.loadingMessages.isEmpty) {
        throw FormatException(
          'Theme ${theme.id} needs cards and loading messages',
        );
      }
    }
  }

  static Future<ThemeProvider> load() async => ThemeProvider.fromJson(
    json.decode(await rootBundle.loadString('assets/data.json'))
        as Map<String, dynamic>,
  );

  static ThemePalette _readDefaultPalette(Map<String, dynamic> json) {
    final palette = json['defaultPalette'];
    if (palette is! Map<String, dynamic>) {
      throw const FormatException(
        'Missing or invalid defaultPalette in assets/data.json. '
        'Rebuild and restart the app to update its bundled assets.',
      );
    }
    return ThemePalette.fromJson(palette);
  }

  final List<ThemeModel> themes;
  final ThemePalette defaultPalette;
  final DateTime? _today;
  final String? _configuredThemeId;

  List<ThemeModel> get seasonalThemes {
    final active =
        themes
            .where((theme) => theme.isActiveOn(_today ?? DateTime.now()))
            .toList()
          ..sort((a, b) => a.priority.compareTo(b.priority));
    if (_configuredThemeId != null) {
      final configured = themes.firstWhere(
        (theme) => theme.id == _configuredThemeId,
      );
      active.remove(configured);
      active.insert(0, configured);
    }
    return active;
  }

  List<ThemeModel> get evergreenThemes =>
      themes
          .where(
            (theme) =>
                theme.season == ThemeSeason.evergreen &&
                theme.id != _configuredThemeId,
          )
          .toList()
        ..sort((a, b) => a.priority.compareTo(b.priority));

  ThemeModel get activeTheme {
    if (seasonalThemes.isNotEmpty) return seasonalThemes.first;
    if (evergreenThemes.isNotEmpty) return evergreenThemes.first;
    return themes.first;
  }

  ThemeData get themeData => _buildThemeData(defaultPalette);

  ThemeData themeDataFor(ThemeModel theme) => _buildThemeData(theme.palette);

  ThemeData _buildThemeData(ThemePalette palette) {
    final onPrimary =
        ThemeData.estimateBrightnessForColor(palette.primary) ==
                Brightness.light
            ? Colors.black
            : Colors.white;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final scheme = ColorScheme.dark(
      primary: palette.primary,
      secondary: palette.secondary,
      surface: palette.card,
      onPrimary: onPrimary,
      onSecondary: palette.text,
      onSurface: palette.text,
    );
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: scheme,
      // System font: SF Pro on iOS.
      fontFamily: '.SF Pro Text',
      scaffoldBackgroundColor: palette.background,
      appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.light,
        backgroundColor: palette.background,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.text,
        selectionHandleColor: palette.accent,
        selectionColor: palette.accent.withValues(alpha: 0.3),
      ),
      splashFactory: NoSplash.splashFactory,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: onPrimary,
          elevation: 0,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: onPrimary,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: onPrimary,
        shape: buttonShape,
      ),
      extensions: [AppColors(accent: palette.accent, card: palette.card)],
    );
  }
}
