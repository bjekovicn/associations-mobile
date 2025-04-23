import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/shared/common_error.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/state/game_state.dart';
import '/core/extensions/extensions.dart';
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
    Future.delayed(Duration(seconds: 3), () {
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
                'IGRA UBRZO POČINJE',
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.3,
                ),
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
