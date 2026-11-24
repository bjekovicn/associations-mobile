import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';

class SplitGameScreenOverlay extends StatelessWidget {
  const SplitGameScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            color: context.colors.successOverlay,
          ),
        ),
        Expanded(
          child: Container(
            color: context.colors.errorOverlayLight,
          ),
        ),
      ],
    );
  }
}
