import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool useTilt;
  final bool useSound;
  final bool showDescription;
  final String language;

  /// True when the settings must offer "Ad privacy" (EU consent).
  final bool adPrivacy;

  const SettingsState({
    required this.useTilt,
    required this.useSound,
    required this.showDescription,
    required this.language,
    this.adPrivacy = false,
  });

  SettingsState copyWith({
    bool? useTilt,
    bool? useSound,
    bool? showDescription,
    String? language,
    bool? adPrivacy,
  }) {
    return SettingsState(
      useTilt: useTilt ?? this.useTilt,
      useSound: useSound ?? this.useSound,
      showDescription: showDescription ?? this.showDescription,
      language: language ?? this.language,
      adPrivacy: adPrivacy ?? this.adPrivacy,
    );
  }

  @override
  List<Object?> get props =>
      [useTilt, useSound, showDescription, language, adPrivacy];
}
