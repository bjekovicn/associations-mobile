import '/app/categories/domain/entities/category_entity.dart';
import '../models/category_local_model.dart';

extension CategoryLocalModelMapper on CategoryLocalModel {
  CategoryEntity toEntity() {
    return CategoryEntity(
      id: businessId,
      name: name,
      photo: photo,
    );
  }
}

extension CategoryLocalEntityMapper on CategoryEntity {
  CategoryLocalModel toLocalModel() {
    return CategoryLocalModel(
      businessId: id,
      name: name,
      photo: photo,
    );
  }
}
