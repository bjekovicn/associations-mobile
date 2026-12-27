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
  bool needsUnlock;

  CategoryLocalModel({
    required this.businessId,
    required this.name,
    this.photo,
    this.needsUnlock = false,
  });

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: businessId,
      name: name,
      photo: photo,
      needsUnlock: needsUnlock,
    );
  }
}
