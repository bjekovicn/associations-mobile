import 'package:flutter/material.dart';

class SplitGameScreenOverlay extends StatelessWidget {
  const SplitGameScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            color: Colors.green.withValues(alpha: 0.6),
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.red.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
