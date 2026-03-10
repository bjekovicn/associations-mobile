import 'package:objectbox/objectbox.dart';

@Entity()
class AnsweredAssociationLocalModel {
  @Id()
  int objectBoxId;

  @Index()
  int associationBusinessId;

  @Index()
  String languageCode;

  DateTime answeredAt;

  AnsweredAssociationLocalModel({
    this.objectBoxId = 0,
    required this.associationBusinessId,
    required this.languageCode,
    DateTime? answeredAt,
  }) : answeredAt = answeredAt ?? DateTime.now();

  String get progressKey => buildProgressKey(languageCode, associationBusinessId);

  static String buildProgressKey(String languageCode, int associationBusinessId) {
    return '$languageCode:$associationBusinessId';
  }
}
