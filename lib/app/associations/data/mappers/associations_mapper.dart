import '/app/associations/data/models/association_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

extension AssociationModelMapper on AssociationModel {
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
  AssociationModel toModel() {
    return AssociationModel(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}
