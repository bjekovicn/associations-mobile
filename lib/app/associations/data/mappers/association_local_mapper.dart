import '/app/associations/data/models/association_local_model.dart';
import '/app/associations/domain/entities/association_entity.dart';
import '/app/associations/domain/entities/category_entity.dart';
import '/app/associations/data/models/category_local_model.dart';

extension AssociationLocalModelMapper on AssociationLocalModel {
  AssociationEntity toEntity(Map<int, CategoryLocalModel> categoryMap) {
    final category = categoryMap[categoryId];
    if (category == null) {
      throw Exception('Category not found for ID: $categoryId');
    }

    return AssociationEntity(
      id: businessId,
      name: name,
      category: CategoryEntity(
        id: category.businessId,
        name: category.name,
        photo: category.photo,
      ),
      description: description,
    );
  }
}

extension AssociationLocalEntityMapper on AssociationEntity {
  AssociationLocalModel toModel() {
    return AssociationLocalModel(
      businessId: id,
      name: name,
      categoryId: category.id,
      description: description,
    );
  }
}
