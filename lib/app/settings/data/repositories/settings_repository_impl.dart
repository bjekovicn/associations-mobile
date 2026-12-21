import 'dart:async';
import 'package:injectable/injectable.dart';
import '/app/seed/data/local/seed_service.dart';
import '/app/settings/data/sources/settings_storage_service.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsStorageService _prefs;
  final SeedService _seedService;

  SettingsRepositoryImpl(this._prefs, this._seedService);

  @override
  String get userUuid => _prefs.userUuid;

  @override
  bool get useTilt => _prefs.useTilt;

  @override
  bool get useSound => _prefs.useSound;

  @override
  bool get showDescription => _prefs.showDescription;

  @override
  String get language => _prefs.language;

  @override
  Stream<String> get languageChanges {
    final notifier = _prefs.languageNotifier;
    late final StreamController<String> controller;

    void onChanged() => controller.add(notifier.value);

    controller = StreamController<String>(
      onListen: () => notifier.addListener(onChanged),
      onCancel: () {
        notifier.removeListener(onChanged);
        controller.close();
      },
    );

    return controller.stream;
  }

  @override
  int get gamesPlayed => _prefs.gamesPlayed;

  @override
  bool get gameReviewed => _prefs.gameReviewed;

  @override
  bool get reviewPromptAttempted => _prefs.reviewPromptAttempted;

  @override
  Future<void> setTilt(bool value) => _prefs.setTilt(value);

  @override
  Future<void> setSound(bool value) => _prefs.setSound(value);

  @override
  Future<void> setShowDescription(bool value) =>
      _prefs.setShowDescription(value);

  @override
  Future<void> setGamesPlayed(int value) => _prefs.setGamesPlayed(value);

  @override
  Future<void> setGameReviewed(bool value) => _prefs.setGameReviewed(value);

  @override
  Future<void> setReviewPromptAttempted(bool value) =>
      _prefs.setReviewPromptAttempted(value);

  @override
  Future<void> changeLanguage(String language) async {
    if (language == _prefs.language) {
      return;
    }

    await _seedService.reseedForLanguageChange(language: language);
  }
}
