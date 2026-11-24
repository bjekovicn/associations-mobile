import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class GameTypeChip extends StatelessWidget {
  const GameTypeChip({
    super.key,
    required this.child,
    required this.color,
  });
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 8,
      top: 8,
      child: Container(
        width: 84,
        height: 30,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: color,
          boxShadow: [
            BoxShadow(
              color: context.colors.shadow,
              blurRadius: 6,
              spreadRadius: 2,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: FittedBox(
          child: child,
        ),
      ),
    );
  }
}
