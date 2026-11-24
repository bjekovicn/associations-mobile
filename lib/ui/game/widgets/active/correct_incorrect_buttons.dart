import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/state/game/game_state.dart';
import '/ui/game/state/game/game_event.dart';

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
                backgroundColor: context.colors.success,
                child: Icon(
                  Icons.done,
                  color: context.colors.onStatus,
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
                backgroundColor: context.colors.error,
                child: Icon(
                  Icons.close,
                  color: context.colors.onStatus,
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
