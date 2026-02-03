import 'package:flutter/material.dart';
import '/core/extensions/extensions.dart';

class GameScore extends StatelessWidget {
  const GameScore.correct({
    super.key,
    required this.count,
  }) : isCorrect = true;

  const GameScore.incorrect({
    super.key,
    required this.count,
  }) : isCorrect = false;

  final int count;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 164,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(12),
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
          '${isCorrect ? context.l10n.correct : context.l10n.incorrect}: $count',
          style: context.textTheme.headlineSmall!.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
