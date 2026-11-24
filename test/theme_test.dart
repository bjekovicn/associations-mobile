import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:associations/core/theme/app_colors.dart';
import 'package:associations/core/theme/app_palette.dart';
import 'package:associations/core/theme/app_theme.dart';

void main() {
  test('AppTheme registers the color extension', () {
    expect(AppTheme.light.extension<AppColors>(), isNotNull);
  });

  test('AppColors maps semantic tokens to the brand palette', () {
    final colors = AppTheme.light.extension<AppColors>()!;

    expect(colors.background, AppPalette.sand);
    expect(colors.primary, AppPalette.plum);
    expect(colors.onPrimary, AppPalette.amber);
    expect(colors.accent, AppPalette.amber);
    expect(colors.success, AppPalette.green);
    expect(colors.error, AppPalette.red);
    expect(colors.primaryGradientColors.first, AppPalette.plum);
    expect(colors.paperGradientColors, hasLength(3));
  });

  test('type scale has real font sizes and the app weights', () {
    final textTheme = AppTheme.light.textTheme;

    expect(textTheme.headlineLarge!.fontSize, 32);
    expect(textTheme.headlineMedium!.fontWeight, FontWeight.w700);
    expect(textTheme.headlineSmall!.fontSize, 24);
    expect(textTheme.headlineSmall!.fontWeight, FontWeight.w500);
    expect(textTheme.titleLarge!.fontSize, 22);
    expect(textTheme.titleMedium!.fontSize, 18);
    expect(textTheme.titleMedium!.fontWeight, FontWeight.w600);
    expect(textTheme.titleSmall!.fontSize, 16);
    expect(textTheme.titleSmall!.fontWeight, FontWeight.w700);
    expect(textTheme.labelLarge!.fontSize, 14);
  });
}
