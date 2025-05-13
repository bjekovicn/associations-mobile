import 'package:flutter/material.dart';

class StyledButton extends StatelessWidget {
  const StyledButton({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.disabled = false,
  });

  final Widget child;
  final void Function()? onTap;
  final EdgeInsetsGeometry? padding;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = !disabled;

    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: const Color(0xff371F41),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 1,
                spreadRadius: 1,
                offset: const Offset(1, 1),
              ),
            ],
          ),
          child: Container(
            alignment: Alignment.center,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomLeft,
                colors: isEnabled
                    ? [
                        Colors.purple.withValues(alpha: 0.8),
                        Colors.deepPurpleAccent.withValues(alpha: 0.4),
                      ]
                    : [
                        Colors.grey.shade600,
                        Colors.grey.shade400,
                      ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
