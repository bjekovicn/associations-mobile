import 'package:objectbox/objectbox.dart';

@Entity()
class AnsweredAssociationLocalModel {
  @Id()
  int objectBoxId;

  @Unique()
  int associationBusinessId;

  DateTime answeredAt;

  AnsweredAssociationLocalModel({
    this.objectBoxId = 0,
    required this.associationBusinessId,
    DateTime? answeredAt,
  }) : answeredAt = answeredAt ?? DateTime.now();
}
