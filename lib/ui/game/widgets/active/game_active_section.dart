import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/ui/shared/widgets/inputs/common_chip.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/game/state/game/game_state.dart';
import '/ui/game/state/game/game_event.dart';
import '/ui/game/widgets/active/game_score.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/active/game_timer.dart';
import '/ui/shared/state/settings/settings_cubit.dart';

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
                              color: state is! NewAssociationGameState
                                  ? context.colors.onStatus
                                  : context.colors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (state.currentAssociation!.description != null &&
                              context.select((SettingsCubit cubit) =>
                                  cubit.state.showDescription))
                            Text(
                              state.currentAssociation!.description!,
                              textAlign: TextAlign.center,
                              style: context.textTheme.headlineSmall!.copyWith(
                                color: state is! NewAssociationGameState
                                    ? context.colors.onStatus
                                    : context.colors.ink,
                              ),
                            ),
                        ],
                        const SizedBox(height: 10),
                        if (state.currentAssociation != null)
                          CommonChip(
                            text: state.currentAssociation!.category.name,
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
