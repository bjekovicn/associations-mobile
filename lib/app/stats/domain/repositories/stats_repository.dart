abstract class StatsRepository {
  /// Games started on this phone.
  int get gamesPlayed;

  Future<void> setGamesPlayed(int value);
}
