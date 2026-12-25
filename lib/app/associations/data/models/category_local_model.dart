import 'package:objectbox/objectbox.dart';

import '/app/associations/domain/entities/category_entity.dart';

@Entity()
class CategoryLocalModel {
  @Id()
  int objectBoxId = 0;

  @Index()
  int businessId;

  String name;
  String? photo;

  CategoryLocalModel({
    required this.businessId,
    required this.name,
    this.photo,
  });

  factory CategoryLocalModel.fromEntity(CategoryEntity entity) {
    return CategoryLocalModel(
      businessId: entity.id,
      name: entity.name,
      photo: entity.photo,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: businessId,
      name: name,
      photo: photo,
    );
  }
}
