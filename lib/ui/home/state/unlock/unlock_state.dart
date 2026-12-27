import 'package:equatable/equatable.dart';

enum UnlockStatus { idle, loading, unlocked, closedEarly, unavailable }

class UnlockState extends Equatable {
  final UnlockStatus status;

  const UnlockState(this.status);

  @override
  List<Object?> get props => [status];
}
