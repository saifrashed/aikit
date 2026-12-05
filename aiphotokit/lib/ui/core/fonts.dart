import 'package:flutter/material.dart';

/// Text styles use the iOS system font (SF Pro) and inherit their color from
/// the active theme, so they follow the default or per-theme palette.
class FontStyles {
  static const TextStyle titleMediumLight = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLargeLight = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyMediumLight = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmallDark = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    color: Colors.black,
  );
}
