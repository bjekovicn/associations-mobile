import 'package:json_annotation/json_annotation.dart';

import '/app/associations/domain/entities/category_entity.dart';

part 'category_remote_model.g.dart';

@JsonSerializable()
class CategoryRemoteModel {
  final int id;
  final String name;
  final String? photo;

  CategoryRemoteModel({
    required this.id,
    required this.name,
    this.photo,
  });

  factory CategoryRemoteModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryRemoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryRemoteModelToJson(this);

  factory CategoryRemoteModel.fromEntity(CategoryEntity entity) {
    return CategoryRemoteModel(
      id: entity.id,
      name: entity.name,
      photo: entity.photo,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      photo: photo,
    );
  }
}
