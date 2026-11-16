import '/app/categories/domain/entities/category_entity.dart';
import '/app/categories/data/remote/models/category_remote_model.dart';

extension CategoryRemoteModelMapper on CategoryRemoteModel {
  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      photo: photo,
    );
  }
}

extension CategoryRemoteEntityMapper on CategoryEntity {
  CategoryRemoteModel toModel() {
    return CategoryRemoteModel(
      id: id,
      name: name,
      photo: photo,
    );
  }
}
