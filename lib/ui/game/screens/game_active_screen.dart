import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/core/extensions/extensions.dart';
import '/ui/shared/widgets/status/common_error.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/state/game/game_state.dart';
import '/ui/game/screens/game_prepare_screen.dart';
import '/ui/game/widgets/active/game_active_section.dart';

class GameActiveScreen extends StatelessWidget {
  const GameActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: switch (context.select<GameBloc, bool?>((bloc) {
        if (bloc.state is CorrectAnswerGameState) {
          return true;
        }
        if (bloc.state is WrongAnswerGameState) {
          return false;
        }
        return null;
      })) {
        true => context.colors.successBackground,
        false => context.colors.errorBackground,
        null => Colors.transparent,
      },
      body: BlocBuilder<GameBloc, GameState>(
        builder: (_, state) {
          if (state is GameErrorState) {
            return CommonError(failure: state.failure);
          }
          if (state is InitialGameState) {
            return GamePrepareScreen();
          }

          return GameActiveSection();
        },
      ),
    );
  }
}
