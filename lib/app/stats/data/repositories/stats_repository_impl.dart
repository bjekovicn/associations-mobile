import 'package:injectable/injectable.dart';
import '/app/stats/data/sources/stats_storage_service.dart';
import '/app/stats/domain/repositories/stats_repository.dart';

@LazySingleton(as: StatsRepository)
class StatsRepositoryImpl implements StatsRepository {
  final StatsStorageService _storage;

  StatsRepositoryImpl(this._storage);

  @override
  int get gamesPlayed => _storage.gamesPlayed;

  @override
  Future<void> setGamesPlayed(int value) => _storage.setGamesPlayed(value);
}
