import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '/core/gen/assets.gen.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/shared/common_button.dart';
import '/ui/game/state/game_state.dart';
import '/ui/game/widgets/game_score.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/history_tile.dart';
import '/ui/game/widgets/review_wrapper.dart';
import '/app/associations/domain/entities/association_entity.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  List<MapEntry<AssociationEntity, bool>>? answers;

  @override
  void initState() {
    final gameBloc = context.read<GameBloc>();
    answers = gameBloc.permanentAnswersCollector.answersMap.entries.toList();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ReviewWrapper(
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
                image: AssetImage(Assets.images.background.path),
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
                  //
                  if (answers != null)
                    ...answers!.map((entry) {
                      final association = entry.key;
                      final isCorrect = entry.value;

                      return HistoryTile(
                        association: association,
                        isCorrect: isCorrect,
                      );
                    }),
                  //
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CommonButton(
                        onPressed: context.nav.pop,
                        text: 'Nazad',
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
