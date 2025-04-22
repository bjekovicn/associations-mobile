import 'package:flutter/material.dart';

import '/core/extensions/extensions.dart';

class GameTypeChip extends StatelessWidget {
  const GameTypeChip({
    super.key,
    required this.text,
    required this.primaryColor,
    required this.secondaryColor,
  });
  final String text;
  final Color primaryColor;
  final Color secondaryColor;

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
          color: primaryColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 6,
              spreadRadius: 2,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: FittedBox(
          child: Text(
            text,
            style: context.textTheme.labelMedium!.copyWith(
              color: secondaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
