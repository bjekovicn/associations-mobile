import 'package:objectbox/objectbox.dart';

@Entity()
class AssociationLocalModel {
  @Id()
  int objectBoxId = 0;

  @Index()
  int businessId;

  String name;
  String? description;

  @Index()
  int categoryId;

  AssociationLocalModel({
    required this.businessId,
    required this.name,
    this.description,
    required this.categoryId,
  });
}
