import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class FullGameScreenOverlay extends StatelessWidget {
  const FullGameScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.colors.paperGradientColors,
          ),
        ),
      ),
    );
  }
}
