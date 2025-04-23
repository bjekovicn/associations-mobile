import 'package:associations/ui/home/widgets/styled_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_state.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/game_score.dart';

class GameOverSection extends StatelessWidget {
  const GameOverSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BlocBuilder<GameBloc, GameState>(
          builder: (_, state) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GameScore.correct(
                  count: state.correctCount,
                ),
                GameScore.incorrect(
                  count: state.incorrectCount,
                )
              ],
            );
          },
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StyledButton(
              padding: EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 8,
              ),
              onTap: context.nav.pop,
              child: Text(
                'Nazad',
                style: context.textTheme.bodyLarge!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        )
      ],
    );
  }
}
