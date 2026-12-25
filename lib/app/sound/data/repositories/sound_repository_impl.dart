import 'package:injectable/injectable.dart';
import '/app/sound/data/services/sound_player_service.dart';
import '/app/sound/domain/repositories/sound_repository.dart';

@LazySingleton(as: SoundRepository)
class SoundRepositoryImpl implements SoundRepository {
  final SoundPlayerService _player;

  SoundRepositoryImpl(this._player);

  @override
  Future<void> playSwipe() => _player.playSwipe();

  @override
  Future<void> playCorrect() => _player.playCorrect();

  @override
  Future<void> playIncorrect() => _player.playIncorrect();
}
