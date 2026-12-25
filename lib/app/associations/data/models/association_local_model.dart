import 'package:objectbox/objectbox.dart';

import '/app/associations/data/models/category_local_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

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

  factory AssociationLocalModel.fromEntity(AssociationEntity entity) {
    return AssociationLocalModel(
      businessId: entity.id,
      name: entity.name,
      categoryId: entity.category.id,
      description: entity.description,
    );
  }

  AssociationEntity toEntity(Map<int, CategoryLocalModel> categoryMap) {
    final category = categoryMap[categoryId];
    if (category == null) {
      throw Exception('Category not found for ID: $categoryId');
    }

    return AssociationEntity(
      id: businessId,
      name: name,
      category: category.toEntity(),
      description: description,
    );
  }
}
