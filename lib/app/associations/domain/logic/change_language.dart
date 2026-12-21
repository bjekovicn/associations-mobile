import 'package:injectable/injectable.dart';
import '/app/associations/domain/repositories/seed_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

/// Switches the app language: first the words, then the setting (which the UI
/// follows), and only then the mark that the database is in that language.
@lazySingleton
class ChangeLanguage {
  final SettingsRepository _settings;
  final SeedRepository _seed;

  ChangeLanguage(this._settings, this._seed);

  Future<void> call(String language) async {
    if (language == _settings.language) {
      return;
    }

    await _seed.replaceData(language: language);
    await _settings.setLanguage(language);
    await _seed.markSeeded(language: language);
  }
}
