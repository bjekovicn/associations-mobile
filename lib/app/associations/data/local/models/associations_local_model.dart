import 'package:objectbox/objectbox.dart';

@Entity()
class AssociationLocalModel {
  @Id()
  int id;

  String name;
  String? description;

  @Index()
  int categoryId;

  String categoryName;

  AssociationLocalModel({
    this.id = 0,
    required this.name,
    this.description,
    required this.categoryId,
    required this.categoryName,
  });
}
