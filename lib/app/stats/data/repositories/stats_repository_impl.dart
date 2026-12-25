import 'package:injectable/injectable.dart';
import '/app/stats/data/services/stats_local_service.dart';
import '/app/stats/domain/repositories/stats_repository.dart';

@LazySingleton(as: StatsRepository)
class StatsRepositoryImpl implements StatsRepository {
  final StatsLocalService _storage;

  StatsRepositoryImpl(this._storage);

  @override
  int get gamesPlayed => _storage.gamesPlayed;

  @override
  Future<void> setGamesPlayed(int value) => _storage.setGamesPlayed(value);
}
