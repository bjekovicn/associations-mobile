import 'package:associations/app/categories/domain/entities/category_entity.dart';

class AssociationEntity {
  final int id;
  final String name;
  final CategoryEntity category;
  final String? description;

  AssociationEntity({
    required this.id,
    required this.name,
    required this.category,
    this.description,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssociationEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
