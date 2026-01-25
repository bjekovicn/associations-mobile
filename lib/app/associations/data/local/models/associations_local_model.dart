import 'package:objectbox/objectbox.dart';

@Entity()
class AssociationLocalModel {
  @Id()
  int objectBoxId = 0;

  @Index()
  int id;

  String name;
  String? description;

  @Index()
  int categoryId;

  String categoryName;

  AssociationLocalModel({
    required this.id,
    required this.name,
    this.description,
    required this.categoryId,
    required this.categoryName,
  });
}
