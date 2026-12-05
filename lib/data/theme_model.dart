import 'package:aiphotokit/data/style_model.dart';
import 'package:flutter/material.dart';

enum ThemeSeason { seasonal, evergreen }

class ThemePalette {
  const ThemePalette({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.card,
    required this.text,
  });

  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color card;
  final Color text;

  factory ThemePalette.fromJson(Map<String, dynamic> json) {
    Color color(String key) {
      final value = json[key] as String;
      if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
        throw FormatException('Invalid theme color for $key: $value');
      }
      return Color(int.parse('FF${value.substring(1)}', radix: 16));
    }

    return ThemePalette(
      primary: color('primary'),
      secondary: color('secondary'),
      accent: color('accent'),
      background: color('background'),
      card: color('card'),
      text: color('text'),
    );
  }
}

class ThemeModel {
  const ThemeModel({
    required this.id,
    required this.name,
    required this.season,
    required this.priority,
    required this.palette,
    required this.imageUrl,
    required this.styles,
    required this.loadingMessages,
    this.startDate,
    this.endDate,
  });

  final String id;
  final String name;
  final ThemeSeason season;
  final int priority;
  final ThemePalette palette;
  final String imageUrl;
  final List<StyleModel> styles;
  final List<String> loadingMessages;
  final String? startDate;
  final String? endDate;

  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    final start = json['startDate'] as String?;
    final end = json['endDate'] as String?;
    if ((start == null) != (end == null)) {
      throw const FormatException('Season dates must both be provided');
    }
    if (start != null) {
      _monthDay(start);
      _monthDay(end!);
    }
    return ThemeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      season: ThemeSeason.values.byName(json['season'] as String),
      priority: json['priority'] as int,
      palette: ThemePalette.fromJson(json['palette'] as Map<String, dynamic>),
      imageUrl: json['icon'] as String,
      styles: List.unmodifiable(
        (json['cards'] as List).map(
          (item) => StyleModel.fromJson(item as Map<String, dynamic>),
        ),
      ),
      loadingMessages: List<String>.unmodifiable(
        (json['loadingMessages'] as List).cast<String>(),
      ),
      startDate: start,
      endDate: end,
    );
  }

  bool isActiveOn(DateTime date) {
    if (season != ThemeSeason.seasonal || startDate == null) return false;
    final start = _monthDay(startDate!);
    final end = _monthDay(endDate!);
    final today = date.month * 100 + date.day;
    return start <= end
        ? today >= start && today <= end
        : today >= start || today <= end;
  }
}

int _monthDay(String value) {
  if (!RegExp(r'^\d{2}-\d{2}$').hasMatch(value)) {
    throw FormatException('Invalid season date: $value');
  }
  final month = int.parse(value.substring(0, 2));
  final day = int.parse(value.substring(3, 5));
  final date = DateTime(2000, month, day);
  if (date.month != month || date.day != day) {
    throw FormatException('Invalid season date: $value');
  }
  return month * 100 + day;
}
