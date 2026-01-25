import '../models/association_remote_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

extension AssociationRemoteModelMapper on AssociationRemoteModel {
  AssociationEntity toEntity() {
    return AssociationEntity(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}

extension AssociationRemoteEntityMapper on AssociationEntity {
  AssociationRemoteModel toModel() {
    return AssociationRemoteModel(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}
