import 'package:injectable/injectable.dart';

import '/core/audio/audio_module.dart';
import '/app/sound/domain/repositories/sound_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: SoundRepository)
class SoundPlayerRepository implements SoundRepository {
  final SoundPlayerService _player;
  final SettingsRepository _settings;

  SoundPlayerRepository(this._player, this._settings);

  @override
  Future<void> playSwipe() async {
    if (_settings.useSound) {
      await _player.playSwipe();
    }
  }

  @override
  Future<void> playCorrect() async {
    if (_settings.useSound) {
      await _player.playCorrect();
    }
  }

  @override
  Future<void> playIncorrect() async {
    if (_settings.useSound) {
      await _player.playIncorrect();
    }
  }
}
