import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/other_games/domain/repositories/other_games_repository.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/ui/home/state/other_game/other_game_state.dart';

/// The card that recommends our other game: shown until the player closes it
/// or it is switched off for everyone in Remote Config.
@injectable
class OtherGameCubit extends Cubit<OtherGameState> {
  final OtherGamesRepository _otherGames;
  final AnalyticsRepository _analytics;

  OtherGameCubit(this._otherGames, this._analytics, PolicyRepository policy)
      : super(
          OtherGameState(
            visible: policy.otherGameCardOn &&
                _otherGames.isAvailable &&
                !_otherGames.cardClosed,
          ),
        ) {
    if (state.visible) {
      _analytics.log(AnalyticsEvent.otherGameShown());
    }
  }

  Future<void> open() async {
    _analytics.log(AnalyticsEvent.otherGameOpen());
    await _otherGames.openStore();
  }

  Future<void> dismiss() async {
    emit(const OtherGameState(visible: false));
    _analytics.log(AnalyticsEvent.otherGameClose());
    await _otherGames.closeCard();
  }
}
