import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/shared/common_error.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/ui/game/widgets/game_over_section.dart';
import '/ui/game/widgets/game_active_section.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    final gameBloc = context.read<GameBloc>();
    Future.delayed(Duration(seconds: 2), () {
      gameBloc.add(FetchAssociationsEvent());
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.select((GameBloc bloc) {
        if (bloc.state is CorrectAnswerGameState) return Colors.green[600];
        if (bloc.state is WrongAnswerGameState) return Colors.red[800];
        return Colors.transparent;
      }),
      body: BlocBuilder<GameBloc, GameState>(
        builder: (_, state) {
          if (state is GameErrorState) {
            return CommonError(failure: state.failure);
          }
          if (state is InitialGameState) {
            return Center(
              child: Text(
                'Igra uskoro počinje',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            );
          }

          if (state is GameOverState) return GameOverSection();

          return GameActiveSection();
        },
      ),
    );
  }
}
