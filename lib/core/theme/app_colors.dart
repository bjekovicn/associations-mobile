import 'package:material_ui/material_ui.dart';
import '/core/theme/app_palette.dart';

/// Semantic color tokens. Widgets read them with `context.colors`.
///
/// Name tokens by role (what the color is for), never by appearance.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.secondary,
    required this.onSecondary,
    required this.ink,
    required this.onImage,
    required this.onStatus,
    required this.success,
    required this.error,
    required this.successBackground,
    required this.errorBackground,
    required this.successOverlay,
    required this.errorOverlay,
    required this.errorOverlayLight,
    required this.shadow,
    required this.lockOverlay,
    required this.toggleOff,
    required this.toggleKnobShadow,
    required this.disabledBorder,
    required this.categoryPlaceholder,
    required this.primaryGradientColors,
    required this.disabledGradientColors,
    required this.paperGradientColors,
  });

  /// Screen and dialog background.
  final Color background;
  final Color surface;

  /// Brand ink: buttons, borders, icons and text on [background].
  final Color primary;
  final Color onPrimary;

  /// Highlight color: active toggle, custom game chip, rating stars.
  final Color accent;
  final Color secondary;
  final Color onSecondary;

  /// Default dark text and icons on light or photo backgrounds.
  final Color ink;

  /// Text on top of photos.
  final Color onImage;

  /// Text and icons on top of [success] and [error] surfaces.
  final Color onStatus;

  final Color success;
  final Color error;

  /// Full screen background while the answer feedback is shown.
  final Color successBackground;
  final Color errorBackground;

  /// Translucent status fills (history tiles, split game screen).
  final Color successOverlay;
  final Color errorOverlay;
  final Color errorOverlayLight;

  final Color shadow;

  /// Darkens the photo of a locked category.
  final Color lockOverlay;

  final Color toggleOff;
  final Color toggleKnobShadow;

  final Color disabledBorder;
  final Color categoryPlaceholder;

  final List<Color> primaryGradientColors;
  final List<Color> disabledGradientColors;
  final List<Color> paperGradientColors;

  static final light = AppColors(
    background: AppPalette.sand,
    surface: AppPalette.white,
    primary: AppPalette.plum,
    onPrimary: AppPalette.amber,
    accent: AppPalette.amber,
    secondary: AppPalette.purple,
    onSecondary: AppPalette.white,
    ink: AppPalette.black,
    onImage: AppPalette.white,
    onStatus: AppPalette.white,
    success: AppPalette.green,
    error: AppPalette.red,
    successBackground: AppPalette.green600,
    errorBackground: AppPalette.red800,
    successOverlay: AppPalette.green.withValues(alpha: 0.6),
    errorOverlay: AppPalette.red.withValues(alpha: 0.6),
    errorOverlayLight: AppPalette.red.withValues(alpha: 0.5),
    shadow: AppPalette.black.withValues(alpha: 0.3),
    lockOverlay: AppPalette.black.withValues(alpha: 0.5),
    toggleOff: AppPalette.deepPurple,
    toggleKnobShadow: AppPalette.black26,
    disabledBorder: AppPalette.grey300,
    categoryPlaceholder: AppPalette.purple200,
    primaryGradientColors: [
      AppPalette.plum,
      AppPalette.purple.withValues(alpha: 0.6),
    ],
    disabledGradientColors: const [AppPalette.grey600, AppPalette.grey500],
    paperGradientColors: const [
      AppPalette.cream100,
      AppPalette.cream200,
      AppPalette.cream300,
    ],
  );

  /// The app has a single light theme, so tokens are not customized per
  /// widget subtree.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
