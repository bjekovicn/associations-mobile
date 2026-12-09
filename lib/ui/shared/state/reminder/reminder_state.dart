import 'package:equatable/equatable.dart';

class ReminderState extends Equatable {
  /// The player's own switch in the settings.
  final bool enabled;

  const ReminderState({required this.enabled});

  @override
  List<Object?> get props => [enabled];
}
