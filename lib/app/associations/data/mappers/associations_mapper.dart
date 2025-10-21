import '../models/remote/association_remote_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

extension AssociationModelMapper on AssociationRemoteModel {
  AssociationEntity toEntity() {
    return AssociationEntity(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}

extension AssociationEntityMapper on AssociationEntity {
  AssociationRemoteModel toModel() {
    return AssociationRemoteModel(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}
