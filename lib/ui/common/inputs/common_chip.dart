import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class CommonChip extends StatelessWidget {
  const CommonChip({
    super.key,
    required this.text,
    this.padding,
    this.color,
  });
  final String text;
  final EdgeInsets? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 10,
          ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color ?? context.colors.secondary,
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 6,
            spreadRadius: 2,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.textTheme.labelLarge!.copyWith(
          color: context.colors.onSecondary,
        ),
      ),
    );
  }
}
