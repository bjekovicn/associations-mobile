import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

/// [reward] is the green button that starts a rewarded ad.
enum CommonButtonType { primary, secondary, tertiary, reward }

enum CommonButtonSize { small, medium, large }

class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.text,
    this.onPressed,
    this.disabled = false,
    this.type = CommonButtonType.primary,
    this.size = CommonButtonSize.medium,
  });

  final String text;
  final void Function()? onPressed;
  final bool disabled;
  final CommonButtonType type;
  final CommonButtonSize size;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = !disabled;
    return InkWell(
      onTap: isEnabled ? onPressed : null,
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.5,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: switch (type) {
              CommonButtonType.primary => context.colors.primary,
              CommonButtonType.secondary => Colors.transparent,
              CommonButtonType.tertiary => Colors.transparent,
              CommonButtonType.reward => context.colors.successBackground,
            },
          ),
          child: Container(
            padding: switch (size) {
              CommonButtonSize.small =>
                const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              CommonButtonSize.medium =>
                const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              CommonButtonSize.large =>
                const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            },
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: switch (type) {
                CommonButtonType.primary => Border.all(
                    width: 4,
                    color: context.colors.primary,
                  ),
                CommonButtonType.secondary => Border.all(
                    width: 4,
                    color: context.colors.primary,
                  ),
                CommonButtonType.tertiary => Border.all(
                    width: 4,
                    color: Colors.transparent,
                  ),
                CommonButtonType.reward => Border.all(
                    width: 4,
                    color: context.colors.successBackground,
                  ),
              },
              gradient: switch (type) {
                CommonButtonType.primary => LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topLeft,
                    colors: isEnabled
                        ? context.colors.primaryGradientColors
                        : context.colors.disabledGradientColors,
                  ),
                CommonButtonType.secondary => null,
                CommonButtonType.tertiary => null,
                CommonButtonType.reward => null,
              },
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: switch (size) {
                CommonButtonSize.small => context.textTheme.labelLarge!,
                CommonButtonSize.medium => context.textTheme.titleSmall!,
                CommonButtonSize.large => context.textTheme.titleMedium!,
              }
                  .copyWith(
                color: switch (type) {
                  CommonButtonType.primary => context.colors.onPrimary,
                  CommonButtonType.secondary => context.colors.primary,
                  CommonButtonType.tertiary => context.colors.primary,
                  CommonButtonType.reward => context.colors.onStatus,
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
