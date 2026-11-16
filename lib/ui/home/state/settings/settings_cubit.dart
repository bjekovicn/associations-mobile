import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/ui/home/state/settings/settings_state.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;
  late final StreamSubscription<String> _languageSubscription;

  SettingsCubit(SettingsRepository repository)
      : _repository = repository,
        super(SettingsState(
          useTilt: repository.useTilt,
          useSound: repository.useSound,
          showDescription: repository.showDescription,
          language: repository.language,
        )) {
    _languageSubscription = _repository.languageChanges.listen(
      (language) => emit(state.copyWith(language: language)),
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

  /// Reseeds the data for [language]. The new language is emitted through the
  /// repository's language stream once it is applied.
  Future<void> changeLanguage(String language) {
    return _repository.changeLanguage(language);
  }

  @override
  Future<void> close() {
    _languageSubscription.cancel();
    return super.close();
  }
}
