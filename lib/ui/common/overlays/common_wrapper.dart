import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class CommonWrapper extends StatelessWidget {
  const CommonWrapper({
    super.key,
    required this.child,
    this.padding,
  });
  final Widget child;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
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
            begin: Alignment.bottomLeft,
            end: Alignment.topLeft,
            colors: context.colors.primaryGradientColors,
          ),
        ),
        child: child,
      ),
    );
  }
}
