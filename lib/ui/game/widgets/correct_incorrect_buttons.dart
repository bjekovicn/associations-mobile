import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_state.dart';
import '/ui/game/state/game_event.dart';

class CorrectIncorrectButtons extends StatelessWidget {
  const CorrectIncorrectButtons({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (_, state) {
        if (state is GameOverState || state is GameErrorState) {
          return const SizedBox();
        }
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              onPressed: () {
                final gameBloc = context.read<GameBloc>();
                gameBloc.add(AnswerCorrectEvent());
              },
              icon: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.green,
                child: Icon(
                  Icons.done,
                  color: Colors.white,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                final gameBloc = context.read<GameBloc>();
                gameBloc.add(AnswerWrongEvent());
              },
              icon: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.red,
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
