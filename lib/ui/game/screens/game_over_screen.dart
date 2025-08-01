import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/di.dart';
import '/gen/assets.gen.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/game/state/game_state.dart';
import '/ui/game/widgets/game_score.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/history_tile.dart';
import '/ui/home/widgets/styled_button.dart';
import '/ui/game/widgets/rate_game_dialog.dart';
import '/core/storage/shared_preferences_module.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final gameBloc = context.read<GameBloc>();
    final answers =
        gameBloc.permanentAnswersCollector.answersMap.entries.toList();

    return SafeArea(
      child: PopScope(
        onPopInvokedWithResult: (didPop, result) async {
          final prefsService = getIt<SharedPreferencesService>();
          if (prefsService.gamesPlayed > 8) return;

          prefsService.setGamesPlayed(prefsService.gamesPlayed + 1);
          if (!prefsService.gameReviewed && prefsService.gamesPlayed % 4 == 0) {
            Future.microtask(
              () {
                if (!context.mounted) return;
                showDialog(
                  context: context,
                  builder: (_) => RateGameDialog(),
                ).then((result) {
                  if (result == null || result == false) return;
                  prefsService.setGameReviewed(true);
                });
              },
            );
          }
        },
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
          ),
          backgroundColor: Color(0xffead39d),
          body: Container(
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(Assets.image.background.path),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 50),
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
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      "Ako ste primetili grešku u nazivu asocijacije ili možda neodgovarajuću kategoriju, prijavite je pritiskom na dugme 'Prijavi'.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  ...answers.map((entry) {
                    final association = entry.key;
                    final isCorrect = entry.value;

                    return HistoryTile(
                      association: association,
                      isCorrect: isCorrect,
                    );
                  }),
                  const SizedBox(height: 20),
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
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
