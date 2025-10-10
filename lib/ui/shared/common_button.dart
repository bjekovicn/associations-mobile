import 'package:flutter/material.dart';

enum ButtonType { primary, secondary, tertiary }

enum ButtonSize { small, medium, large }

class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.text,
    this.onPressed,
    this.disabled = false,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
  });

  final String text;
  final void Function()? onPressed;
  final bool disabled;
  final ButtonType type;
  final ButtonSize size;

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
              ButtonType.primary => const Color(0xff371F41),
              ButtonType.secondary => Colors.transparent,
              ButtonType.tertiary => Colors.transparent,
            },
          ),
          child: Container(
            padding: switch (size) {
              ButtonSize.small =>
                const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              ButtonSize.medium =>
                const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              ButtonSize.large =>
                const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            },
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: switch (type) {
                ButtonType.primary => Border.all(
                    width: 4,
                    color: const Color(0xff371F41),
                  ),
                ButtonType.secondary => Border.all(
                    width: 4,
                    color: const Color(0xff371F41),
                  ),
                ButtonType.tertiary => Border.all(
                    width: 4,
                    color: Colors.transparent,
                  ),
              },
              gradient: switch (type) {
                ButtonType.primary => LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topLeft,
                    colors: isEnabled
                        ? [
                            const Color(0xff371F41),
                            Colors.purple.withValues(alpha: 0.6),
                          ]
                        : [
                            Colors.grey.shade600,
                            Colors.grey.shade500,
                          ],
                  ),
                ButtonType.secondary => null,
                ButtonType.tertiary => null,
              },
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: switch (size) {
                  ButtonSize.small => 14,
                  ButtonSize.medium => 16,
                  ButtonSize.large => 18,
                },
                color: switch (type) {
                  ButtonType.primary => Colors.amber,
                  ButtonType.secondary => const Color(0xff371F41),
                  ButtonType.tertiary => const Color(0xff371F41),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
