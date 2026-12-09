import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/core/gen/assets.gen.dart';
import '/ui/game/state/game/game_bloc.dart';
import '/ui/shared/widgets/common_button.dart';
import '/ui/game/state/game/game_state.dart';
import '/ui/game/widgets/active/game_score.dart';
import '/core/extensions/extensions.dart';
import '/ui/game/widgets/history_tile.dart';
import '/ui/game/widgets/review/review_wrapper.dart';
import '/ui/shared/state/reminder/reminder_cubit.dart';
import '/app/associations/domain/entities/association_entity.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  List<MapEntry<AssociationEntity, bool>>? answers;
  bool _leaving = false;

  @override
  void initState() {
    final gameBloc = context.read<GameBloc>();
    answers = gameBloc.permanentAnswersCollector.answersMap.entries.toList();

    super.initState();
  }

  /// Leaving the results is the break for an interstitial; the notification
  /// permission, if it is time to ask, comes after it.
  Future<void> _leave() async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    final reminders = context.read<ReminderCubit>();
    await context.read<GameBloc>().leaveResults();
    if (mounted) {
      context.nav.pop();
    }
    unawaited(reminders.afterGame());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _leave();
        }
      },
      child: SafeArea(
        child: ReviewWrapper(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Colors.transparent,
            ),
            backgroundColor: context.colors.background,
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
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        context.l10n.errorInAssociation,
                        textAlign: TextAlign.center,
                        style: context.textTheme.labelLarge,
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
                          onPressed: _leave,
                          text: context.l10n.back,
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
      ),
    );
  }
}
