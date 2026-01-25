import 'package:objectbox/objectbox.dart';

@Entity()
class AnsweredAssociationLocalModel {
  @Id()
  int objectBoxId;

  int associationId;
  DateTime answeredAt;

  AnsweredAssociationLocalModel({
    this.objectBoxId = 0,
    required this.associationId,
    DateTime? answeredAt,
  }) : answeredAt = answeredAt ?? DateTime.now();
}
