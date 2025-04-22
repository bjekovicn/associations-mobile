import 'package:flutter/material.dart';

class SplitScreenOverlay extends StatelessWidget {
  const SplitScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            color: Colors.green.withValues(alpha: 0.4),
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.red.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
