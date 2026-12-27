import 'package:injectable/injectable.dart';

import '/app/unlocks/data/services/unlocks_local_service.dart';
import '/app/unlocks/domain/repositories/unlocks_repository.dart';

@LazySingleton(as: UnlocksRepository)
class UnlocksRepositoryImpl implements UnlocksRepository {
  final UnlocksLocalService _storage;

  UnlocksRepositoryImpl(this._storage);

  @override
  DateTime? unlockedUntil(int categoryId, {required String language}) {
    final ms = _storage.unlockedUntilMs(language, categoryId);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> unlock(
    int categoryId, {
    required String language,
    required DateTime until,
  }) =>
      _storage.setUnlockedUntilMs(
        language,
        categoryId,
        until.millisecondsSinceEpoch,
      );
}
