import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool useTilt;
  final bool useSound;
  final bool showDescription;
  final String language;

  const SettingsState({
    required this.useTilt,
    required this.useSound,
    required this.showDescription,
    required this.language,
  });

  SettingsState copyWith({
    bool? useTilt,
    bool? useSound,
    bool? showDescription,
    String? language,
  }) {
    return SettingsState(
      useTilt: useTilt ?? this.useTilt,
      useSound: useSound ?? this.useSound,
      showDescription: showDescription ?? this.showDescription,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [useTilt, useSound, showDescription, language];
}
