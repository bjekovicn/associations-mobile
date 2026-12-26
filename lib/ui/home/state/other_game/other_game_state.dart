import 'package:equatable/equatable.dart';

class OtherGameState extends Equatable {
  final bool visible;

  const OtherGameState({required this.visible});

  @override
  List<Object?> get props => [visible];
}
