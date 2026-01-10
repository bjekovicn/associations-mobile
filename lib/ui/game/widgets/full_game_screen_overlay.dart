import 'package:flutter/material.dart';

class FullGameScreenOverlay extends StatelessWidget {
  const FullGameScreenOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F0E6),
              Color(0xFFE1D9CC),
              Color(0xFFD1C6B8),
            ],
          ),
        ),
      ),
    );
  }
}
