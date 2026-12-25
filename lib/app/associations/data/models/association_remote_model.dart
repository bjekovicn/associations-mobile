import 'package:json_annotation/json_annotation.dart';
import '/app/associations/data/models/category_remote_model.dart';
import '/app/associations/domain/entities/association_entity.dart';

part 'association_remote_model.g.dart';

@JsonSerializable()
class AssociationRemoteModel {
  final int id;
  final String name;
  final String? description;
  final CategoryRemoteModel category;

  AssociationRemoteModel({
    required this.id,
    required this.name,
    this.description,
    required this.category,
  });

  factory AssociationRemoteModel.fromJson(Map<String, dynamic> json) =>
      _$AssociationRemoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssociationRemoteModelToJson(this);

  factory AssociationRemoteModel.fromEntity(AssociationEntity entity) {
    return AssociationRemoteModel(
      id: entity.id,
      name: entity.name,
      category: CategoryRemoteModel.fromEntity(entity.category),
      description: entity.description,
    );
  }

  AssociationEntity toEntity() {
    return AssociationEntity(
      id: id,
      name: name,
      category: category.toEntity(),
      description: description,
    );
  }
}
