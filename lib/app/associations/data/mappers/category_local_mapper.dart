import '/app/associations/data/models/category_local_model.dart';
import '/app/associations/domain/entities/category_entity.dart';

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
  CategoryLocalModel toModel() {
    return CategoryLocalModel(
      businessId: id,
      name: name,
      photo: photo,
    );
  }
}
