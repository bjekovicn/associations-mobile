import 'package:material_ui/material_ui.dart';

/// The type scale of the app. Roles keep the Material names, only the values
/// used by the app are customized. Widgets use `context.textTheme.<role>` and
/// never set font size or weight themselves.
abstract final class AppTypography {
  /// [base] must be the localized text theme (with font sizes).
  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      headlineLarge: base.headlineLarge!.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
      ),
      headlineMedium: base.headlineMedium!.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: base.headlineSmall!.copyWith(
        fontWeight: FontWeight.w500,
      ),
      titleLarge: base.titleLarge!.copyWith(
        fontWeight: FontWeight.w500,
      ),
      titleMedium: base.titleMedium!.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.titleSmall!.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
