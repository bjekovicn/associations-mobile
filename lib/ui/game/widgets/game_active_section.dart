import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_state.dart';
import '/ui/game/state/game_event.dart';
import '/ui/game/widgets/game_score.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/game_timer.dart';

class GameActiveSection extends StatelessWidget {
  const GameActiveSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (_, state) {
        return SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  GameScore.correct(
                    count: state.correctCount,
                  ),
                  if (state.currentAssociation != null)
                    GameTimer(
                      onTimerEnd: () {
                        final gameBloc = context.read<GameBloc>();
                        gameBloc.add(GameEndEvent(
                          correctCounter: state.correctCount,
                          incorrectCounter: state.incorrectCount,
                        ));
                      },
                    ),
                  GameScore.incorrect(
                    count: state.incorrectCount,
                  )
                ],
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (state.currentAssociation != null) ...[
                          Text(
                            state.currentAssociation!.name,
                            textAlign: TextAlign.center,
                            style: context.textTheme.headlineLarge!.copyWith(
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.2,
                              color: state is! NewAssociationGameState
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (state.currentAssociation!.description != null)
                            Text(
                              state.currentAssociation!.description!,
                              textAlign: TextAlign.center,
                              style: context.textTheme.headlineSmall!.copyWith(
                                color: state is! NewAssociationGameState
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                        ],
                        const SizedBox(height: 10),
                        if (state.currentAssociation != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.purple,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              state.currentAssociation!.categoryName,
                              textAlign: TextAlign.center,
                              style: context.textTheme.labelLarge!
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
