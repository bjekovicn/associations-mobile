import 'package:material_ui/material_ui.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/app_palette.dart';
import '/core/theme/app_typography.dart';

abstract final class AppTheme {
  static final ThemeData light = _buildLight();

  static ThemeData _buildLight() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppPalette.deepPurple),
      useMaterial3: true,
    );

    // The raw theme has no font sizes. They are added by the localization
    // geometry, so the same is done here to build the scale with real sizes.
    final localized = Typography.englishLike2021.merge(base.textTheme);

    return base.copyWith(
      textTheme: AppTypography.textTheme(localized),
      extensions: [AppColors.light],
    );
  }
}
