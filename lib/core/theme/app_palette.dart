import 'package:flutter/painting.dart';

/// Raw color values of the app. This is the only place where color literals
/// may be written. Widgets never use the palette directly, they use the
/// semantic tokens from [AppColors].
abstract final class AppPalette {
  // Brand
  static const plum = Color(0xFF371F41);
  static const sand = Color(0xFFEAD39D);
  static const amber = Color(0xFFFFC107);
  static const purple = Color(0xFF9C27B0);
  static const purple200 = Color(0xFFCE93D8);
  static const deepPurple = Color(0xFF673AB7);

  // Paper gradient
  static const cream100 = Color(0xFFF5F0E6);
  static const cream200 = Color(0xFFE1D9CC);
  static const cream300 = Color(0xFFD1C6B8);

  // Status
  static const green = Color(0xFF4CAF50);
  static const green600 = Color(0xFF43A047);
  static const red = Color(0xFFF44336);
  static const red800 = Color(0xFFC62828);

  // Neutrals
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const black26 = Color(0x42000000);
  static const grey300 = Color(0xFFE0E0E0);
  static const grey500 = Color(0xFF9E9E9E);
  static const grey600 = Color(0xFF757575);
}
