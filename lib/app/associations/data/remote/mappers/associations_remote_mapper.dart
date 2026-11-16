import '/app/categories/data/remote/mappers/category_remote_mappers.dart';
import '/app/associations/data/remote/models/association_remote_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

extension AssociationRemoteModelMapper on AssociationRemoteModel {
  AssociationEntity toEntity() {
    return AssociationEntity(
      id: id,
      name: name,
      category: category.toEntity(),
      description: description,
    );
  }
}

extension AssociationRemoteEntityMapper on AssociationEntity {
  AssociationRemoteModel toModel() {
    return AssociationRemoteModel(
      id: id,
      name: name,
      category: category.toModel(),
      description: description,
    );
  }
}
