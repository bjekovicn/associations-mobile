import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/associations/domain/logic/change_language.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/ui/shared/state/settings/settings_state.dart';

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;
  final AdsRepository _ads;
  final ChangeLanguage _changeLanguage;
  late final StreamSubscription<String> _languageSubscription;
  late final StreamSubscription<void> _adsSubscription;

  SettingsCubit(
    SettingsRepository repository,
    AdsRepository ads,
    this._changeLanguage,
  )   : _repository = repository,
        _ads = ads,
        super(SettingsState(
          useTilt: repository.useTilt,
          useSound: repository.useSound,
          showDescription: repository.showDescription,
          language: repository.language,
          adPrivacy: ads.privacyOptionsRequired,
        )) {
    _languageSubscription = _repository.languageChanges.listen(
      (language) => emit(state.copyWith(language: language)),
    );
    _adsSubscription = _ads.changes.listen(
      (_) => emit(state.copyWith(adPrivacy: _ads.privacyOptionsRequired)),
    );
  }

  Future<void> setTilt(bool value) async {
    await _repository.setTilt(value);
    emit(state.copyWith(useTilt: value));
  }

  Future<void> setSound(bool value) async {
    await _repository.setSound(value);
    emit(state.copyWith(useSound: value));
  }

  Future<void> setShowDescription(bool value) async {
    await _repository.setShowDescription(value);
    emit(state.copyWith(showDescription: value));
  }

  /// Replaces the words with those of [language]. The new language is emitted through the
  /// repository's language stream once it is applied.
  Future<void> changeLanguage(String language) {
    return _changeLanguage(language);
  }

  /// Opens the ad consent form again (shown only when [SettingsState.adPrivacy]).
  Future<void> showAdPrivacy() => _ads.showPrivacyOptions();

  @override
  Future<void> close() {
    _languageSubscription.cancel();
    _adsSubscription.cancel();
    return super.close();
  }
}
