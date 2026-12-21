import 'dart:async';
import 'package:injectable/injectable.dart';
import '/app/settings/data/sources/settings_storage_service.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsStorageService _storage;

  SettingsRepositoryImpl(this._storage);

  @override
  bool get useTilt => _storage.useTilt;

  @override
  bool get useSound => _storage.useSound;

  @override
  bool get showDescription => _storage.showDescription;

  @override
  String get language => _storage.language;

  @override
  Stream<String> get languageChanges {
    final notifier = _storage.languageNotifier;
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
  Future<void> setTilt(bool value) => _storage.setTilt(value);

  @override
  Future<void> setSound(bool value) => _storage.setSound(value);

  @override
  Future<void> setShowDescription(bool value) =>
      _storage.setShowDescription(value);

  @override
  Future<void> setLanguage(String language) => _storage.setLanguage(language);
}
