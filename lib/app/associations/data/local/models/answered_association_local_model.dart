import 'package:objectbox/objectbox.dart';

@Entity()
class AnsweredAssociationLocalModel {
  @Id()
  int id;

  int associationId;
  DateTime answeredAt;

  AnsweredAssociationLocalModel({
    this.id = 0,
    required this.associationId,
    DateTime? answeredAt,
  }) : answeredAt = answeredAt ?? DateTime.now();
}
