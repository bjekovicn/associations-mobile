import '../models/associations_local_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

extension AssociationLocalModelMapper on AssociationLocalModel {
  AssociationEntity toEntity() {
    return AssociationEntity(
      id: id,
      name: name,
      categoryName: categoryName,
      description: description,
    );
  }
}

extension AssociationEntityToLocalMapper on AssociationEntity {
  AssociationLocalModel toLocalModel({required int categoryId}) {
    return AssociationLocalModel(
      id: id,
      name: name,
      categoryId: categoryId,
      categoryName: categoryName,
      description: description,
    );
  }
}
